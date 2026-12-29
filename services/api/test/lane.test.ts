import { describe, expect, it } from "vitest";
import { dayOf, dayStart, freeSlots, isoDay, type Station } from "../src/calendar";
import { MAX_LATE_MOVES, plan, type LaneJob } from "../src/lane";

// Saturday 2027-01-02 in Baghdad, open 09:00 to 20:00 with a break 13:00 to 14:00.
const day = dayOf(Date.UTC(2027, 0, 2, 9) / 1000);
const t = (hour: number, minute = 0) => dayStart(day) + hour * 3600 + minute * 60;
const station: Station = {
  paused: false, stepMin: 30, graceMin: 10, daysAhead: 2, closures: [],
  hours: [6, 0].map((weekday) => ({ weekday, opensMin: 540, closesMin: 1200 })),
  breaks: [{ weekday: 6, startsMin: 780, endsMin: 840 }],
};
const booking = (id: string, start: number, minutes = 60, more: Partial<LaneJob> = {}): LaneJob => ({
  id, source: "booking", status: "waiting", slot_start: start, slot_end: start + minutes * 60, promised_start: start,
  arrived_at: null, moved_late_at: null, late_moves: 0, ...more,
});
const walkIn = (id: string, at: number, minutes = 60, slot = at) =>
  booking(id, slot, minutes, { source: "walk_in", arrived_at: at });
const starts = (jobs: LaneJob[], at: number) =>
  Object.fromEntries([...plan(jobs, station, at).slots].map(([id, [s]]) => [id, s]));

describe("free times", () => {
  const free = (busy: [number, number][], minutes: number, at: number, s = station) => freeSlots(s, busy, minutes, at);
  it("fit whole between opening, break, other cars and closing", () => {
    const [today, tomorrow] = free([[t(10), t(11)]], 60, t(8));
    expect(today).toEqual({ day: "2027-01-02",
      starts: [t(9), t(11), t(11, 30), t(12), ...[14, 15, 16, 17, 18].flatMap((h) => [t(h), t(h, 30)]), t(19)] });
    expect(tomorrow!.day).toBe("2027-01-03");
    expect(tomorrow!.starts).toHaveLength(21);
  });
  it("are never in the past, on a day off, or while bookings are paused", () => {
    expect(free([], 60, t(18, 30))[0]!.starts).toEqual([t(19)]);
    expect(free([], 60, t(8)).map((d) => d.day)).toEqual(["2027-01-02", "2027-01-03"]); // Monday has no hours
    expect(free([], 60, t(8), { ...station, closures: [{ first: isoDay(day), last: isoDay(day) }] }).map((d) => d.day)).toEqual(["2027-01-03"]);
    expect(free([], 60, t(8), { ...station, paused: true })).toEqual([]);
    expect(free([], 700, t(8))).toEqual([]);
  });
});

describe("the queue", () => {
  it("leaves cars that are on time where they are", () => {
    const jobs = [booking("a", t(10)), booking("b", t(11)), walkIn("w", t(9), 30)];
    expect(starts(jobs, t(9))).toEqual({ a: t(10), b: t(11), w: t(9) });
  });

  it("puts a walk-in in the first gap that is long enough, never over a booking or a break", () => {
    expect(starts([booking("a", t(9, 30)), walkIn("w", t(9), 60)], t(9))).toMatchObject({ a: t(9, 30), w: t(10, 30) });
    expect(starts([booking("a", t(11)), walkIn("w", t(12), 90)], t(12)).w).toBe(t(14));
  });

  it("keeps walk-ins in the order they came", () => {
    expect(starts([walkIn("second", t(9, 1)), walkIn("first", t(9))], t(9, 2)))
      .toEqual({ first: t(9, 2), second: t(10, 2) });
  });

  it("moves an absent car behind everyone waiting today, and lets the others keep their time", () => {
    const next = plan([booking("late", t(9)), booking("b", t(10)), walkIn("w", t(9), 30, t(11)), booking("tomorrow", t(34))], station, t(9, 11));
    expect(next.late).toEqual(new Set(["late"]));
    expect(next.slots.get("w")![0]).toBe(t(9, 11));
    expect(next.slots.get("b")![0]).toBe(t(10));
    expect(next.slots.get("late")![0]).toBe(t(11));
    expect(next.slots.get("tomorrow")![0]).toBe(t(34));
  });

  it("waits for the grace period, and never calls a car at the station late", () => {
    expect(plan([booking("a", t(9))], station, t(9, 10)).late.size).toBe(0);
    const here = plan([booking("a", t(9), 60, { arrived_at: t(8, 50) })], station, t(9, 40));
    expect(here.late.size).toBe(0);
    expect(here.slots.get("a")![0]).toBe(t(9, 40));
  });

  it("does not blame the next customer for a wash that ran over", () => {
    const washing = booking("a", t(9), 60, { status: "washing", arrived_at: t(9) });
    let b = booking("b", t(10));
    // Even if the minute job has not run for half an hour.
    const over = plan([washing, b], station, t(10, 30));
    expect(over.late.size).toBe(0);
    expect(over.slots.get("a")).toEqual([t(9), t(10, 35)]);
    expect(over.slots.get("b")![0]).toBe(t(10, 35));
    // The lane frees at 10:32: b has its grace from now, not from the promise.
    b = { ...b, slot_start: t(10, 35), slot_end: t(11, 35) };
    const freed = plan([b], station, t(10, 32));
    expect(freed.late.size).toBe(0);
    expect(freed.slots.get("b")![0]).toBe(t(10, 32));
    b = { ...b, slot_start: t(10, 32), slot_end: t(11, 32) };
    expect(plan([b], station, t(10, 41)).late.size).toBe(0);
    expect(plan([b], station, t(10, 43)).late).toEqual(new Set(["b"]));
  });

  it("returns a pushed car to its promised time when the lane frees early, never before it", () => {
    const b = booking("b", t(10), 60, { slot_start: t(10, 20), slot_end: t(11, 20) });
    expect(starts([b], t(9, 50)).b).toBe(t(10));
  });

  it("gives up on a car that keeps missing its turn, or misses it after closing or overnight", () => {
    const moved = booking("a", t(10), 60, { moved_late_at: t(9, 11), late_moves: MAX_LATE_MOVES });
    expect(plan([moved], station, t(10, 11)).noShows).toEqual(["a"]);
    expect(plan([booking("a", t(19))], station, t(20, 1)).noShows).toEqual(["a"]);
    expect(plan([booking("a", t(19))], station, t(33)).noShows).toEqual(["a"]);
    expect(plan([walkIn("w", t(19))], station, t(33)).noShows).toEqual(["w"]);
    // The last booking of the day still gets its second chance.
    expect(plan([booking("a", t(19))], station, t(19, 11)).late).toEqual(new Set(["a"]));
  });

  it("never lets two cars overlap, whatever the day looks like", () => {
    let seed = 7;
    const random = (n: number) => (seed = (seed * 48271) % 2147483647) % n;
    for (let round = 0; round < 500; round++) {
      const at = t(9 + random(10), random(60));
      const jobs = Array.from({ length: 1 + random(12) }, (_, i) => {
        const start = t(8 + random(12), random(12) * 5), minutes = 10 + random(120);
        return random(2) ? walkIn(`j${i}`, at - random(3600), minutes, start)
          : booking(`j${i}`, start, minutes, { arrived_at: random(3) ? null : at - 60, moved_late_at: random(4) ? null : at - 900, late_moves: random(3) });
      });
      if (random(2)) Object.assign(jobs[0]!, { status: "washing", slot_start: at - 600 });
      const next = plan(jobs, station, at);
      const spans = [...next.slots.values()].sort((a, b) => a[0] - b[0]);
      spans.slice(1).forEach(([s], i) => expect(s).toBeGreaterThanOrEqual(spans[i]![1]));
      expect(next.slots.size + next.noShows.length).toBe(jobs.length);
    }
  });
});
