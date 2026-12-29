import { Hono } from "hono";
import { audit } from "./audit";
import { dayOf, isoDay, openSpan, readStation } from "./calendar";
import { ApiError, DAY_PATTERN, readFlag, readInput, readInt, readList, readOptional, readText, type App } from "./http";
import { readOrders } from "./sales";

const invalid = (field: string) => new ApiError(400, "INVALID_INPUT", { field });

async function readSettings(db: D1Database) {
  const [station, hours, breaks, closures] = await db.batch<Record<string, unknown>>([
    db.prepare(`SELECT bookings_paused, slot_step_min AS slotStepMin, late_grace_min AS lateGraceMin, reminder_min AS reminderMin,
      booking_days_ahead AS bookingDaysAhead FROM station WHERE id = 1`),
    db.prepare("SELECT weekday, is_open, opens_min AS opensMin, closes_min AS closesMin FROM working_hours ORDER BY weekday"),
    db.prepare("SELECT weekday, starts_min AS startsMin, ends_min AS endsMin FROM breaks ORDER BY weekday, starts_min"),
    db.prepare("SELECT first_day AS firstDay, last_day AS lastDay, reason FROM closures ORDER BY first_day"),
  ]);
  const { bookings_paused, ...rest } = station!.results[0]!;
  return { bookingsPaused: bookings_paused === 1, ...rest,
    hours: hours!.results.map(({ is_open, ...h }) => ({ ...h, open: is_open === 1 })), breaks: breaks!.results, closures: closures!.results };
}

/** Cars already booked for a time the station is now closed. Nothing is cancelled behind the manager's back. */
async function outsideHours(db: D1Database) {
  const [station, waiting] = await Promise.all([readStation(db), readOrders(db, "j.status = 'waiting'", [], "ORDER BY j.slot_start LIMIT 300")]);
  return waiting.filter((o) => {
    const open = openSpan(station, dayOf(o.wash!.start));
    return !open || o.wash!.start < open[0] || o.wash!.start >= open[1];
  });
}

export const station = new Hono<App>();
station.get("/", async (c) => c.json({ settings: await readSettings(c.env.DB), outsideHours: await outsideHours(c.env.DB) }));

/** The whole of the settings at once: what is not sent is gone. */
station.put("/", async (c) => {
  const input = await readInput(c), db = c.env.DB, before = await readSettings(db);
  const step = readInt(input, "slotStepMin", 5, 60);
  if (![5, 10, 15, 20, 30, 60].includes(step)) throw invalid("slotStepMin");
  const hours = readList(input, "hours", 7, (h) => ({ weekday: readInt(h, "weekday", 0, 6), open: readFlag(h, "open"),
    opens: readOptional(h, "opensMin", (i, f) => readInt(i, f, 0, 1439)), closes: readOptional(h, "closesMin", (i, f) => readInt(i, f, 1, 1440)) }));
  if (new Set(hours.map((h) => h.weekday)).size !== 7) throw invalid("hours");
  if (hours.some((h) => h.open && (h.opens === null || h.closes === null || h.opens >= h.closes))) throw invalid("hours");
  const breaks = readList(input, "breaks", 28, (b) => ({ weekday: readInt(b, "weekday", 0, 6), starts: readInt(b, "startsMin", 0, 1439), ends: readInt(b, "endsMin", 1, 1440) }));
  if (breaks.some((b) => b.starts >= b.ends)) throw invalid("breaks");
  const day = (i: Record<string, unknown>, field: string) => {
    const text = readText(i, field, 10, 10);
    if (!DAY_PATTERN.test(text) || Number.isNaN(Date.parse(text)) || isoDay(Date.parse(text) / 86400_000) !== text) throw invalid("closures");
    return text;
  };
  const closures = readList(input, "closures", 100, (x) => ({ first: day(x, "firstDay"), last: day(x, "lastDay"),
    reason: readOptional(x, "reason", (i, f) => readText(i, f, 0, 100)) || null }));
  if (closures.some((x) => x.first > x.last)) throw invalid("closures");
  const id = () => crypto.randomUUID();
  await db.batch([
    db.prepare(`UPDATE station SET bookings_paused = ?, slot_step_min = ?, late_grace_min = ?, reminder_min = ?, booking_days_ahead = ?,
      updated_at = unixepoch() WHERE id = 1`).bind(readFlag(input, "bookingsPaused") ? 1 : 0, step, readInt(input, "lateGraceMin", 0, 120),
      readInt(input, "reminderMin", 5, 1440), readInt(input, "bookingDaysAhead", 1, 60)),
    ...hours.map((h) => db.prepare("UPDATE working_hours SET is_open = ?, opens_min = ?, closes_min = ? WHERE weekday = ?")
      .bind(h.open ? 1 : 0, h.opens, h.closes, h.weekday)),
    db.prepare("DELETE FROM breaks"),
    ...breaks.map((b) => db.prepare("INSERT INTO breaks VALUES (?, ?, ?, ?)").bind(id(), b.weekday, b.starts, b.ends)),
    db.prepare("DELETE FROM closures"),
    ...closures.map((x) => db.prepare("INSERT INTO closures VALUES (?, ?, ?, ?)").bind(id(), x.first, x.last, x.reason)),
    audit(db, c.get("user").id, "station.changed", "station", "1", { before, after: input }),
  ]);
  return c.json({ settings: await readSettings(db), outsideHours: await outsideHours(db) });
});
