import { Hono } from "hono";
import { audit } from "./audit";
import { ApiError, now, readInput, readInt, readOptional, readText3, type App } from "./http";

/**
 * Writes a due campaign to every customer who has an account, in their language, and marks it sent, in one
 * transaction. It appears in the app at once. Push needs a registered device; without one that is what the row says.
 */
export async function sendCampaigns(db: D1Database): Promise<void> {
  const at = now();
  const { results } = await db.prepare("SELECT id FROM campaigns WHERE status = 'scheduled' AND send_at <= ? LIMIT 5").bind(at).all<{ id: string }>();
  for (const { id } of results) await db.batch([
    db.prepare(`INSERT INTO notifications (id, user_id, kind, dedupe_key, title, body, campaign_id, status, created_at)
      SELECT lower(hex(randomblob(16))), u.id, 'campaign', 'campaign:' || c.id || ':' || u.id, c.title_json ->> u.locale, c.body_json ->> u.locale, c.id,
        CASE WHEN EXISTS (SELECT 1 FROM devices d WHERE d.user_id = u.id AND d.marketing_allowed = 1) THEN 'pending' ELSE 'no_device' END, ?2
      FROM campaigns c JOIN users u ON u.role = 'customer' AND u.is_active = 1 AND u.password_hash IS NOT NULL
      WHERE c.id = ?1 AND c.status = 'scheduled' ON CONFLICT DO NOTHING`).bind(id, at),
    db.prepare("UPDATE campaigns SET status = 'sent' WHERE id = ? AND status = 'scheduled'").bind(id),
  ]);
}

export const campaigns = new Hono<App>();
campaigns.get("/", async (c) => {
  const { results } = await c.env.DB.prepare(`SELECT c.id, c.title_json, c.body_json, c.send_at AS sendAt, c.status,
      (SELECT count(*) FROM notifications n WHERE n.campaign_id = c.id) AS recipients,
      (SELECT count(*) FROM notifications n WHERE n.campaign_id = c.id AND n.read_at IS NOT NULL) AS readers
    FROM campaigns c ORDER BY c.send_at DESC LIMIT 100`).all<{ title_json: string; body_json: string }>();
  return c.json({ items: results.map(({ title_json, body_json, ...r }) =>
    ({ ...r, title: JSON.parse(title_json) as unknown, body: JSON.parse(body_json) as unknown })) });
});
campaigns.post("/", async (c) => {
  const input = await readInput(c), db = c.env.DB, id = crypto.randomUUID(), at = now();
  const text = (field: string, max: number) => {
    const [ar, en, ckb] = readText3(input, field, 1, max);
    return JSON.stringify({ ar, en, ckb });
  };
  const title = text("title", 80), body = text("body", 500);
  const sendAt = readOptional(input, "sendAt", (i, f) => readInt(i, f, at - 60, at + 366 * 86400)) ?? at;
  await db.batch([
    // A second press of the button is not a second message.
    db.prepare(`INSERT INTO campaigns (id, title_json, body_json, send_at) SELECT ?1, ?2, ?3, ?4 WHERE NOT EXISTS
      (SELECT 1 FROM campaigns WHERE title_json = ?2 AND body_json = ?3 AND status <> 'cancelled' AND created_at > ?5)`).bind(id, title, body, sendAt, at - 600),
    audit(db, c.get("user").id, "campaign.created", "campaign", id, { after: input }),
  ]);
  await sendCampaigns(db);
  return c.json({ id }, 201);
});
campaigns.post("/:id/cancel", async (c) => {
  const db = c.env.DB, id = c.req.param("id");
  const { meta } = await db.prepare("UPDATE campaigns SET status = 'cancelled' WHERE id = ? AND status = 'scheduled'").bind(id).run();
  if (!meta.changes) throw new ApiError(409, "BAD_TRANSITION");
  await audit(db, c.get("user").id, "campaign.cancelled", "campaign", id).run();
  return c.body(null, 204);
});
