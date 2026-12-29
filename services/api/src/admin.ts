import { Hono } from "hono";
import { requireUser } from "./auth";
import {
  ApiError, limitBody, now, readFlag, readIds, readInput, readInt, readName, readPhone, readProducts, readText, readText3, type App, type Input,
} from "./http";
import { arrive, changeLane, complete, start, undoStart } from "./lane";
import { hashPassword } from "./password";
import { normalizePhone } from "./phone";
import { cancelOrder, once, pay, readOrders, walkIn } from "./sales";
import { decideClaim, insertVehicle, listClaims, plateKey, readVehicle, VEHICLE } from "./vehicles";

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

/** The lane now: the car being washed first, then everyone waiting today and later, in order. */
admin.get("/lane", async (c) => {
  await changeLane(c.env.DB);
  return c.json({ items: await readOrders(c.env.DB, "j.status IN ('waiting','washing')", [], "ORDER BY j.status = 'waiting', j.slot_start LIMIT 200") });
});

/** The confirmations everything else follows from. */
const steps = { arrive, start, "undo-start": undoStart, complete };
admin.post("/orders/:id/wash/:step", async (c) => {
  const step = steps[c.req.param("step") as keyof typeof steps], id = c.req.param("id"), db = c.env.DB;
  const job = await db.prepare("SELECT job_id FROM orders WHERE id = ?").bind(id).first<string | null>("job_id");
  if (!step || !job) throw new ApiError(404, "NOT_FOUND");
  try { await step(db, job); } catch (error) {
    if (/wash_jobs\.status/.test(String(error))) throw new ApiError(409, "LANE_BUSY");
    if (String(error).includes("BAD_TRANSITION")) throw new ApiError(409, "BAD_TRANSITION");
    throw error;
  }
  return c.json({ order: (await readOrders(db, "o.id = ?", [id]))[0] });
});

admin.post("/orders/:id/pay", async (c) => {
  await pay(c.env.DB, c.req.param("id"), readInt(await readInput(c), "tendered", 0, 1e9), c.get("user").id);
  return c.json({ order: (await readOrders(c.env.DB, "o.id = ?", [c.req.param("id")]))[0] });
});

admin.post("/orders/:id/cancel", async (c) => {
  await cancelOrder(c.env.DB, c.req.param("id"), "admin", c.get("user").id);
  return c.json({ order: (await readOrders(c.env.DB, "o.id = ?", [c.req.param("id")]))[0] });
});

/** By phone, plate or the text of a QR code. A plate finds only the customer it is linked to now. */
admin.get("/customers", async (c) => {
  const q = (c.req.query("q") ?? "").trim().slice(0, 80), db = c.env.DB;
  const { results } = await db.prepare(`SELECT u.id, u.full_name AS fullName, u.phone,
      (SELECT coalesce(sum(delta), 0) FROM loyalty_entries l WHERE l.user_id = u.id) AS stamps FROM users u
    WHERE u.role = 'customer' AND (u.phone = ? OR u.qr_token = ?
      OR u.id = (SELECT user_id FROM vehicles WHERE plate_key = ? AND removed_at IS NULL))`)
    .bind(normalizePhone(q) ?? "", q, plateKey(q) || "-").all<{ id: string }>();
  const cars = await db.prepare(`SELECT ${VEHICLE}, user_id FROM vehicles WHERE removed_at IS NULL
      AND user_id IN (SELECT value FROM json_each(?)) ORDER BY created_at`)
    .bind(JSON.stringify(results.map((r) => r.id))).all<{ user_id: string }>();
  return c.json({ items: results.map((r) => ({
    ...r, vehicles: cars.results.filter((v) => v.user_id === r.id).map(({ user_id: _, ...v }) => v),
  })) });
});

/** Someone new at the counter. They open the account itself later, with a code sent to this phone. */
admin.post("/customers", async (c) => {
  const input = await readInput(c), id = crypto.randomUUID();
  const { meta } = await c.env.DB.prepare(`INSERT INTO users (id, role, full_name, phone, qr_token) VALUES (?, 'customer', ?, ?, ?)
    ON CONFLICT(phone) DO NOTHING`).bind(id, readName(input), readPhone(input), crypto.randomUUID() + crypto.randomUUID()).run();
  if (!meta.changes) throw new ApiError(409, "PHONE_TAKEN");
  return c.json({ id }, 201);
});
const customerExists = async (db: D1Database, id: string) => {
  if (!await db.prepare("SELECT 1 FROM users WHERE id = ? AND role = 'customer'").bind(id).first()) throw new ApiError(404, "NOT_FOUND");
};
admin.post("/customers/:id/vehicles", async (c) => {
  await customerExists(c.env.DB, c.req.param("id"));
  return c.json({ id: await insertVehicle(c.env.DB, c.req.param("id"), readVehicle(await readInput(c))) }, 201);
});

admin.post("/walk-ins", async (c) => {
  const input = await readInput(c), db = c.env.DB, userId = readText(input, "customerId", 1, 64);
  const wash = {
    userId, vehicleId: readText(input, "vehicleId", 1, 64), photoIds: [], expectedTotal: null,
    basket: { serviceIds: readIds(input, "serviceIds", 10), products: readProducts(input), freeWash: readFlag(input, "freeWash") },
  };
  const id = await once(c, input, (order, record) => walkIn(db, order, record, wash));
  return c.json({ order: (await readOrders(db, "o.id = ?", [id]))[0] }, 201);
});

admin.get("/plate-claims", async (c) => c.json({ items: await listClaims(c.env.DB) }));
admin.post("/plate-claims/:id/:decision{approve|reject}", async (c) => {
  await decideClaim(c.env.DB, c.req.param("id"), c.req.param("decision") === "approve", c.get("user").id);
  return c.body(null, 204);
});

const productValues = (input: Input) => [
  ...readText3(input, "name", 1, 80), ...readText3(input, "description", 0, 1000), readText(input, "category", 1, 40),
  readInt(input, "price", 0, 1e8), readInt(input, "lowStockAt", 0, 10000),
  input.imageId == null ? null : readText(input, "imageId", 1, 64), readFlag(input, "active") ? 1 : 0,
];
/** All products, hidden ones too, with the ones running out first. */
admin.get("/products", async (c) => {
  const { results } = await c.env.DB.prepare(`SELECT *, stock <= low_stock_at AS is_low FROM products
    ORDER BY is_active DESC, is_low DESC, name_ar LIMIT 500`).all();
  return c.json({ items: results });
});
admin.post("/products", async (c) => {
  const id = crypto.randomUUID();
  await c.env.DB.prepare(`INSERT INTO products (id, name_ar, name_en, name_ckb, description_ar, description_en, description_ckb,
    category, price, low_stock_at, image_id, is_active) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
    .bind(id, ...productValues(await readInput(c))).run();
  return c.json({ id }, 201);
});
admin.put("/products/:id", async (c) => {
  const { meta } = await c.env.DB.prepare(`UPDATE products SET name_ar = ?, name_en = ?, name_ckb = ?, description_ar = ?, description_en = ?,
    description_ckb = ?, category = ?, price = ?, low_stock_at = ?, image_id = ?, is_active = ?, updated_at = unixepoch() WHERE id = ?`)
    .bind(...productValues(await readInput(c)), c.req.param("id")).run();
  if (!meta.changes) throw new ApiError(404, "NOT_FOUND");
  return c.body(null, 204);
});
/** A delivery adds; a correction adds or takes away, and has to say why. */
admin.post("/products/:id/stock", async (c) => {
  const input = await readInput(c), db = c.env.DB, id = c.req.param("id");
  const reason = input.reason == null ? null : readText(input, "reason", 2, 200);
  const delta = readInt(input, "delta", reason ? -100000 : 1, 100000);
  if (delta === 0) throw new ApiError(400, "INVALID_INPUT", { field: "delta" });
  if (!await db.prepare("SELECT 1 FROM products WHERE id = ?").bind(id).first()) throw new ApiError(404, "NOT_FOUND");
  await once(c, input, (movement, record) => db.batch([
    db.prepare("INSERT INTO stock_movements (id, product_id, kind, delta, reason, created_by) VALUES (?, ?, ?, ?, ?, ?)")
      .bind(movement, id, reason ? "correction" : "restock", delta, reason, c.get("user").id), record]));
  return c.json({ stock: await db.prepare("SELECT stock FROM products WHERE id = ?").bind(id).first("stock") });
});
