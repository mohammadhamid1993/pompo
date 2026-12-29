import { dayOf, firstFit, openSpan, readStation, type Span, type Station } from "./calendar";
import { ApiError, now } from "./http";
import { cancelStatements } from "./sales";

export interface LaneJob {
  id: string; source: "booking" | "walk_in"; status: "waiting" | "washing";
  slot_start: number; slot_end: number; promised_start: number;
  arrived_at: number | null; moved_late_at: number | null; late_moves: number;
}
/** After this many moves to the end of the queue, the next miss is a no-show. */
export const MAX_LATE_MOVES = 2;
/** An overrunning wash holds the lane this much further each time, so the queue is not redrawn every minute. */
const OVERRUN = 300;

export interface Plan { slots: Map<string, Span>; late: Set<string>; noShows: string[] }

/**
 * Lays every live car on the one lane. Bookings are placed first, never before their promised time; walk-ins
 * and latecomers fill what is left in the order they joined. Nothing here starts or finishes a wash:
 * only the manager's confirmation does.
 */
export function plan(jobs: readonly LaneJob[], station: Station, at: number): Plan {
  const today = dayOf(at), grace = station.graceMin * 60;
  const result: Plan = { slots: new Map(), late: new Set(), noShows: [] };
  const busy: Span[] = [];
  const place = (job: LaneJob, start: number) => {
    const span: Span = [start, start + job.slot_end - job.slot_start];
    busy.push(span);
    result.slots.set(job.id, span);
  };

  const washing = jobs.find((j) => j.status === "washing");
  if (washing) {
    const span: Span = [washing.slot_start, washing.slot_end > at ? washing.slot_end : at + OVERRUN];
    busy.push(span);
    result.slots.set(washing.id, span);
  }

  const waiting = jobs.filter((j) => j.status === "waiting");
  const queued = (j: LaneJob) => j.source === "walk_in" || j.moved_late_at !== null;
  const joined = (j: LaneJob) => j.moved_late_at ?? j.arrived_at ?? j.promised_start;
  const order = [
    ...waiting.filter((j) => !queued(j)).sort((a, b) => a.promised_start - b.promised_start),
    ...waiting.filter(queued).sort((a, b) => joined(a) - joined(b)),
  ];
  const late: LaneJob[] = [];
  for (const job of order) {
    // Yesterday's arrival says nothing about today.
    const here = job.arrived_at !== null && dayOf(job.arrived_at) === today;
    if (!here && dayOf(job.slot_start) < today) { result.noShows.push(job.id); continue; }
    const from = here ? Math.max(at, queued(job) ? at : job.promised_start)
      : queued(job) ? job.slot_start
      // Pushed back by an overrun and the lane freed early: closer to the promise again, but not into the past.
      : Math.max(job.promised_start, Math.min(job.slot_start, at));
    const start = firstFit(station, busy, from, job.slot_end - job.slot_start);
    // Judged by where the car stands now, so waiting behind an overrun never counts as being late.
    if (!here && start + grace < at) late.push(job);
    else place(job, start);
  }
  const closes = openSpan(station, today)?.[1] ?? 0;
  for (const job of late) {
    const end = Math.max(at, ...busy.filter(([s]) => dayOf(s) === today).map(([, e]) => e));
    const start = firstFit(station, busy, end, job.slot_end - job.slot_start);
    if (job.late_moves >= MAX_LATE_MOVES || start >= closes) { result.noShows.push(job.id); continue; }
    result.late.add(job.id);
    place(job, start);
  }
  return result;
}

export const readLane = async (db: D1Database) => (await db.prepare(`SELECT id, source, status, slot_start, slot_end,
    promised_start, arrived_at, moved_late_at, late_moves FROM wash_jobs WHERE status IN ('waiting','washing')`)
  .all<LaneJob>()).results;

/** Edits the jobs in memory and returns what to write around the new plan. */
type Change = (jobs: LaneJob[], at: number) => { before?: D1PreparedStatement[]; after?: D1PreparedStatement[] };
const FAR = 10_000_000_000;
/** Where a job is inserted before the plan gives it its place. */
export const PARKED = 2 * FAR;

/**
 * Applies a change and the plan that follows from it in one transaction. If a booking slipped in after the lane
 * was read, the database refuses the overlap and the plan is made again.
 */
export async function changeLane(db: D1Database, change: Change = () => ({}), at = now()): Promise<void> {
  for (let attempt = 1; ; attempt++) {
    const [jobs, station] = await Promise.all([readLane(db), readStation(db)]);
    const old = new Map(jobs.map((j) => [j.id, [j.slot_start, j.slot_end] as Span]));
    const { before = [], after = [] } = change(jobs, at);
    const next = plan(jobs, station, at);
    const moved = [...next.slots].filter(([id, [s, e]]) => old.get(id)?.[0] !== s || old.get(id)?.[1] !== e);
    const statements = [
      // Out of the way first, so cars can trade places without meeting on the way.
      ...moved.map(([id]) => db.prepare(`UPDATE wash_jobs SET slot_start = slot_start + ${FAR}, slot_end = slot_end + ${FAR}
        WHERE id = ? AND status IN ('waiting','washing')`).bind(id)),
      ...before,
      ...next.noShows.flatMap((id) => cancelStatements(db, { jobId: id }, "admin", null, at, "no_show")),
      ...moved.map(([id, [s, e]]) => next.late.has(id)
        ? db.prepare(`UPDATE wash_jobs SET slot_start = ?, slot_end = ?, moved_late_at = ?, late_moves = late_moves + 1 WHERE id = ?`).bind(s, e, at, id)
        : db.prepare("UPDATE wash_jobs SET slot_start = ?, slot_end = ? WHERE id = ?").bind(s, e, id)),
      ...after,
    ];
    if (!statements.length) return;
    try {
      await db.batch(statements);
      return;
    } catch (error) {
      if (!String(error).includes("SLOT_TAKEN") || attempt === 5) throw error;
    }
  }
}

const job = (jobs: LaneJob[], id: string, status: LaneJob["status"]) => {
  const found = jobs.find((j) => j.id === id);
  if (!found) throw new ApiError(404, "NOT_FOUND");
  if (found.status !== status) throw new ApiError(409, "BAD_TRANSITION");
  return found;
};

export const arrive = (db: D1Database, id: string, at = now()) => changeLane(db, (jobs) => {
  job(jobs, id, "waiting").arrived_at ??= at;
  return { before: [db.prepare("UPDATE wash_jobs SET arrived_at = coalesce(arrived_at, ?) WHERE id = ?").bind(at, id)] };
}, at);

export const start = (db: D1Database, id: string, at = now()) => changeLane(db, (jobs) => {
  const car = job(jobs, id, "waiting");
  if (jobs.some((j) => j.status === "washing")) throw new ApiError(409, "LANE_BUSY");
  [car.status, car.arrived_at] = ["washing", car.arrived_at ?? at];
  [car.slot_start, car.slot_end] = [at, at + car.slot_end - car.slot_start];
  return { before: [db.prepare("UPDATE wash_jobs SET status = 'washing', started_at = ?1, arrived_at = coalesce(arrived_at, ?1) WHERE id = ?2").bind(at, id)] };
}, at);

/** The start button was pressed by mistake. */
export const undoStart = (db: D1Database, id: string, at = now()) => changeLane(db, (jobs) => {
  const car = job(jobs, id, "washing");
  [car.status, car.arrived_at] = ["waiting", at];
  return { before: [db.prepare("UPDATE wash_jobs SET status = 'waiting', started_at = NULL, arrived_at = ? WHERE id = ?").bind(at, id)] };
}, at);

export const complete = (db: D1Database, id: string, at = now()) => changeLane(db, (jobs) => {
  jobs.splice(jobs.indexOf(job(jobs, id, "washing")), 1);
  return { before: [db.prepare("UPDATE wash_jobs SET status = 'completed', completed_at = ? WHERE id = ?").bind(at, id)] };
}, at);
