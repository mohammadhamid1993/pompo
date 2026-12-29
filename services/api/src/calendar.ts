/** Iraq keeps UTC+3 all year. A day is counted from 1970-01-01, local time. */
const OFFSET = 3 * 3600;
export const DAY = 86400;
export const dayOf = (at: number) => Math.floor((at + OFFSET) / DAY);
export const dayStart = (day: number) => day * DAY - OFFSET;
/** 0 Sunday to 6 Saturday. */
export const weekdayOf = (day: number) => (day + 4) % 7;
export const isoDay = (day: number) => new Date(day * DAY * 1000).toISOString().slice(0, 10);

export type Span = readonly [start: number, end: number];
export interface Station {
  paused: boolean; stepMin: number; graceMin: number; daysAhead: number;
  hours: { weekday: number; opensMin: number; closesMin: number }[];
  breaks: { weekday: number; startsMin: number; endsMin: number }[];
  closures: { first: string; last: string }[];
}

export async function readStation(db: D1Database): Promise<Station> {
  const [station, hours, breaks, closures] = await db.batch<Record<string, number>>([
    db.prepare("SELECT bookings_paused, slot_step_min, late_grace_min, booking_days_ahead FROM station WHERE id = 1"),
    db.prepare("SELECT weekday, opens_min AS opensMin, closes_min AS closesMin FROM working_hours WHERE is_open = 1"),
    db.prepare("SELECT weekday, starts_min AS startsMin, ends_min AS endsMin FROM breaks"),
    db.prepare("SELECT first_day AS first, last_day AS last FROM closures"),
  ]);
  const s = station!.results[0]!;
  return {
    paused: s.bookings_paused === 1, stepMin: s.slot_step_min!, graceMin: s.late_grace_min!, daysAhead: s.booking_days_ahead!,
    hours: hours!.results as unknown as Station["hours"],
    breaks: breaks!.results as unknown as Station["breaks"],
    closures: closures!.results as unknown as Station["closures"],
  };
}

/** Opening to closing, or null on a day the station does not work. */
export function openSpan(station: Station, day: number): Span | null {
  const iso = isoDay(day);
  if (station.closures.some((c) => c.first <= iso && iso <= c.last)) return null;
  const hours = station.hours.find((h) => h.weekday === weekdayOf(day));
  return hours ? [dayStart(day) + hours.opensMin * 60, dayStart(day) + hours.closesMin * 60] : null;
}
const breaksOn = (station: Station, day: number): Span[] => station.breaks
  .filter((b) => b.weekday === weekdayOf(day))
  .map((b) => [dayStart(day) + b.startsMin * 60, dayStart(day) + b.endsMin * 60]);

/** The first start at or after [from] where the lane is free for [length] seconds, breaks included.
 *  Closing time is not a limit here: a queue that ran over is finished, not abandoned. */
export function firstFit(station: Station, busy: readonly Span[], from: number, length: number): number {
  for (let start = from; ;) {
    // Breaks can leave no gap long enough for a wash. After three days of looking, the wash wins.
    const breaks = start - from < 3 * DAY ? [...breaksOn(station, dayOf(start)), ...breaksOn(station, dayOf(start + length))] : [];
    const blocks = [...busy, ...breaks];
    const block = blocks.find(([s, e]) => s < start + length && e > start);
    if (!block) return start;
    start = block[1];
  }
}

/** Every start a customer may choose, by day. A wash has to fit whole between opening, breaks and closing. */
export function freeSlots(station: Station, busy: readonly Span[], durationMin: number, now: number) {
  const days: { day: string; starts: number[] }[] = [];
  if (station.paused) return days;
  const today = dayOf(now), length = durationMin * 60;
  for (let day = today; day <= today + station.daysAhead; day++) {
    const open = openSpan(station, day);
    if (!open) continue;
    const blocks = [...busy.filter(([s, e]) => s < open[1] && e > open[0]), ...breaksOn(station, day)];
    const starts: number[] = [];
    for (let s = open[0]; s + length <= open[1]; s += station.stepMin * 60)
      if (s > now && !blocks.some(([a, b]) => a < s + length && b > s)) starts.push(s);
    if (starts.length) days.push({ day: isoDay(day), starts });
  }
  return days;
}
