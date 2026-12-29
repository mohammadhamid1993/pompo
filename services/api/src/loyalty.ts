import { audit } from "./audit";
import { FREE_AFTER } from "./sales";

export async function readLoyalty(db: D1Database, userId: string) {
  const [balance, history] = await db.batch<Record<string, string | number | null>>([
    db.prepare("SELECT coalesce(sum(delta), 0) AS n FROM loyalty_entries WHERE user_id = ?").bind(userId),
    db.prepare(`SELECT l.kind, l.delta, l.reason, l.created_at AS at, v.make, v.model, v.plate,
        (SELECT json_group_array(json_object('ar', s.name_ar, 'en', s.name_en, 'ckb', s.name_ckb)) FROM wash_job_services w
          JOIN services s ON s.id = w.service_id WHERE w.job_id = l.job_id) AS services
      FROM loyalty_entries l LEFT JOIN wash_jobs j ON j.id = l.job_id LEFT JOIN vehicles v ON v.id = j.vehicle_id
      WHERE l.user_id = ? ORDER BY l.created_at DESC, l.rowid DESC LIMIT 50`).bind(userId),
  ]);
  const stamps = Number(balance!.results[0]!.n);
  return { stamps, freeAfter: FREE_AFTER, freeWashes: Math.floor(stamps / FREE_AFTER),
    history: history!.results.map((h) => ({ ...h, services: JSON.parse(String(h.services)) as unknown })) };
}

/** Entries are never edited: a mistake is put right by a new entry that says why. */
export const correctLoyalty = (db: D1Database, id: string, record: D1PreparedStatement, userId: string, delta: number, reason: string, admin: string) =>
  db.batch([
    db.prepare("INSERT INTO loyalty_entries (id, user_id, kind, delta, reason, created_by) VALUES (?, ?, 'correction', ?, ?, ?)")
      .bind(id, userId, delta, reason, admin),
    audit(db, admin, "loyalty.corrected", "user", userId, { reason, after: { delta } }),
    record,
  ]);
