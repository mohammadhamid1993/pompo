import { Hono } from "hono";
import { requireUser } from "./auth";
import { ApiError, limitBody, now, type App } from "./http";
import { hashPassword } from "./password";

const PAGE = 30;
/** The manager sends the code by hand over WhatsApp, so it has to outlive a busy moment. */
const CODE_SECONDS = 3600;

/** Everything under /v1/admin. The guard is on the router, so a new route here cannot forget it. */
export const admin = new Hono<App>();
admin.use(limitBody(64 * 1024), requireUser("admin"));
admin.use(async (c, next) => { await next(); c.header("Cache-Control", "no-store"); });

/** Open requests, oldest first: whoever waited longest is answered first. */
admin.get("/password-resets", async (c) => {
  const [, after, afterId] = /^(\d{1,12})_([\w-]{1,64})$/.exec(c.req.query("cursor") ?? "") ?? [null, "0", ""];
  const { results } = await c.env.DB.prepare(`SELECT r.id, r.status, r.requested_at, r.code_expires_at, r.attempts,
        u.full_name, u.phone, u.locale FROM password_resets r JOIN users u ON u.id = r.user_id
      WHERE r.status IN ('requested','issued') AND (r.requested_at, r.id) > (?, ?)
      ORDER BY r.requested_at, r.id LIMIT ?`).bind(Number(after), afterId!, PAGE + 1)
    .all<{ id: string; status: string; requested_at: number; code_expires_at: number | null; attempts: number;
      full_name: string; phone: string; locale: string }>();
  const page = results.slice(0, PAGE), last = page.at(-1);
  return c.json({
    items: page.map((r) => ({
      id: r.id, status: r.status, requestedAt: r.requested_at, codeExpiresAt: r.code_expires_at, attempts: r.attempts,
      customer: { fullName: r.full_name, phone: r.phone, locale: r.locale },
    })),
    nextCursor: results.length > PAGE ? `${last!.requested_at}_${last!.id}` : null,
  });
});

/** Creates the code, or replaces it. It is shown in this answer only; the database keeps its hash. */
admin.post("/password-resets/:id/code", async (c) => {
  const db = c.env.DB, id = c.req.param("id"), at = now();
  const code = String(crypto.getRandomValues(new Uint32Array(1))[0]! % 1e8).padStart(8, "0");
  const hash = await hashPassword(code);
  const [updated, , customer] = await db.batch<{ full_name: string; phone: string; locale: string }>([
    db.prepare(`UPDATE password_resets SET status = 'issued', code_hash = ?, code_expires_at = ?, issued_at = ?, attempts = 0
      WHERE id = ? AND status IN ('requested','issued')`).bind(hash, at + CODE_SECONDS, at, id),
    db.prepare(`INSERT INTO audit_log (actor_id, action, entity, entity_id)
      SELECT ?, 'password_reset.issued', 'password_reset', id FROM password_resets WHERE id = ? AND code_hash = ?`)
      .bind(c.get("user").id, id, hash),
    db.prepare(`SELECT u.full_name, u.phone, u.locale FROM password_resets r JOIN users u ON u.id = r.user_id
      WHERE r.id = ?`).bind(id),
  ]);
  if (updated!.meta.changes !== 1) throw new ApiError(404, "NOT_FOUND");
  const { full_name, phone, locale } = customer!.results[0]!;
  return c.json({ code, expiresAt: at + CODE_SECONDS, customer: { fullName: full_name, phone, locale } });
});

admin.post("/password-resets/:id/dismiss", async (c) => {
  const db = c.env.DB, id = c.req.param("id");
  const [, updated] = await db.batch([
    db.prepare(`INSERT INTO audit_log (actor_id, action, entity, entity_id)
      SELECT ?, 'password_reset.dismissed', 'password_reset', id FROM password_resets
      WHERE id = ? AND status IN ('requested','issued')`).bind(c.get("user").id, id),
    db.prepare(`UPDATE password_resets SET status = 'dismissed', code_hash = NULL, code_expires_at = NULL
      WHERE id = ? AND status IN ('requested','issued')`).bind(id),
  ]);
  if (updated!.meta.changes !== 1) throw new ApiError(404, "NOT_FOUND");
  return c.body(null, 204);
});
