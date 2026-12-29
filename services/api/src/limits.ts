import type { Context } from "hono";
import { ApiError, now, type App } from "./http";

const encoder = new TextEncoder();
export async function sha256(value: string): Promise<string> {
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", encoder.encode(value)));
  return Array.from(digest, (b) => b.toString(16).padStart(2, "0")).join("");
}

export interface Limit { key: string; max: number; seconds: number }

/** Counts one attempt against every limit, before the work it protects. */
export async function takeAttempt(db: D1Database, limits: Limit[]): Promise<void> {
  const at = now();
  const rows = await db.batch<{ window_start: number; count: number }>(await Promise.all(limits.map(async (l) =>
    db.prepare(`INSERT INTO rate_limits VALUES (?1, ?2, 1) ON CONFLICT(key) DO UPDATE SET
        count = CASE WHEN window_start <= ?3 THEN 1 ELSE count + 1 END,
        window_start = CASE WHEN window_start <= ?3 THEN ?2 ELSE window_start END
      RETURNING window_start, count`).bind(await sha256(l.key), at, at - l.seconds))));
  limits.forEach((l, i) => {
    const row = rows[i]!.results[0]!;
    if (row.count > l.max) throw new ApiError(429, "RATE_LIMITED", { retryAfter: row.window_start + l.seconds - at });
  });
}

export const forgetAttempts = async (db: D1Database, key: string) =>
  db.prepare("DELETE FROM rate_limits WHERE key = ?").bind(await sha256(key)).run();

/** Set by Cloudflare and not forgeable from outside. Absent in local development. */
export const address = (c: Context<App>) => c.req.header("CF-Connecting-IP") ?? "local";

const quarter = 15 * 60;
const pairKey = (c: Context<App>, phone: string) => `pair:${address(c)}:${phone}`;
/**
 * Guessing a password or a code. The address limit is loose because Iraqi mobile networks
 * put many customers behind one address; the tight limit is address and phone together.
 */
export const takeGuess = (c: Context<App>, phone: string) => takeAttempt(c.env.DB, [
  { key: pairKey(c, phone), max: 8, seconds: quarter },
  { key: `phone:${phone}`, max: 60, seconds: 3600 },
  { key: `address:${address(c)}`, max: 100, seconds: quarter },
]);
export const forgetGuesses = (c: Context<App>, phone: string) => forgetAttempts(c.env.DB, pairKey(c, phone));
