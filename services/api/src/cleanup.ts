import type { Env } from "./env";
import { now } from "./http";
import { releaseHolds } from "./sales";

const DAY = 86400;

/** Runs nightly. Removes what has expired, and pictures no booking, service or product uses. */
export async function cleanUp({ DB, MEDIA }: Env): Promise<void> {
  const yesterday = now() - DAY;
  await DB.batch([
    DB.prepare("DELETE FROM sessions WHERE expires_at < ?1 OR revoked_at < ?1").bind(yesterday),
    DB.prepare("DELETE FROM rate_limits WHERE window_start < ?").bind(yesterday),
    DB.prepare("DELETE FROM idempotency_keys WHERE created_at < ?").bind(yesterday - 6 * DAY),
  ]);
  await releaseHolds(DB);
  const { results } = await DB.prepare(`DELETE FROM media WHERE id IN (
      SELECT m.id FROM media m WHERE m.created_at < ?
        AND NOT EXISTS (SELECT 1 FROM wash_job_photos p WHERE p.media_id = m.id)
        AND NOT EXISTS (SELECT 1 FROM service_media s WHERE s.media_id = m.id)
        AND NOT EXISTS (SELECT 1 FROM products p WHERE p.image_id = m.id) LIMIT 500)
    RETURNING r2_key`).bind(yesterday).all<{ r2_key: string }>();
  if (results.length) await MEDIA.delete(results.map((r) => r.r2_key));
}
