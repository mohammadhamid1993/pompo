import { Hono } from "hono";
import { audit } from "./audit";
import { requireUser } from "./auth";
import { campaigns } from "./campaigns";
import { readBasket, readSlots } from "./customer";
import {
  ApiError, limitBody, now, PAGE as LIST, readCursor, readInput, readInt, readName, readOptional, readPhone, readText, type App, type Input,
} from "./http";
import { arrive, changeLane, complete, start, undoStart } from "./lane";
import { correctLoyalty, readLoyalty } from "./loyalty";
import { hashPassword } from "./password";
import { latinDigits, normalizePhone } from "./phone";
import { promotions } from "./promotions";
import { reports } from "./reports";
import { book, cancelOrder, once, orderProducts, pay, quote, readOrders, walkIn } from "./sales";
import { shelf } from "./shelf";
import { station } from "./station";
import { decideClaim, insertVehicle, listClaims, plateKey, readVehicle, removeVehicle, updateVehicle, VEHICLE } from "./vehicles";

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
  return c.json({ order: await orderOf(db, id) });
});

admin.post("/orders/:id/pay", async (c) => {
  await pay(c.env.DB, c.req.param("id"), readInt(await readInput(c), "tendered", 0, 1e9), c.get("user").id);
  return c.json({ order: await orderOf(c.env.DB, c.req.param("id")) });
});

admin.post("/orders/:id/cancel", async (c) => {
  await cancelOrder(c.env.DB, c.req.param("id"), "admin", c.get("user").id);
  await audit(c.env.DB, c.get("user").id, "order.cancelled", "order", c.req.param("id")).run();
  return c.json({ order: await orderOf(c.env.DB, c.req.param("id")) });
});

/** Everything sold or booked. "due" is what waits for cash at the counter. */
const VIEWS = {
  all: "1 = 1", paid: "o.status = 'paid'", cancelled: "o.status = 'cancelled'",
  due: "o.status = 'open' AND (o.job_id IS NULL OR j.status = 'completed')",
};
admin.get("/orders", async (c) => {
  const [at, id] = readCursor(c), db = c.env.DB, q = latinDigits(c.req.query("q") ?? "").trim();
  const view = VIEWS[(c.req.query("view") ?? "all") as keyof typeof VIEWS];
  if (!view) throw new ApiError(400, "INVALID_INPUT", { field: "view" });
  const [match, args] = /^\d{1,9}$/.test(q) ? ["AND ? IN (o.number, j.number, n.number)", [Number(q)]] : ["", []];
  const orders = await readOrders(db, `${view} ${match} AND (o.created_at, o.id) < (?, ?)`, [...args, at, id],
    `ORDER BY o.created_at DESC, o.id DESC LIMIT ${LIST + 1}`);
  const items = orders.slice(0, LIST), last = items.at(-1);
  return c.json({ items, nextCursor: orders.length > LIST ? `${last!.createdAt}_${last!.id}` : null });
});
const orderOf = async (db: D1Database, id: string) => {
  const [order] = await readOrders(db, "o.id = ?", [id]);
  if (!order) throw new ApiError(404, "NOT_FOUND");
  return order;
};
admin.get("/orders/:id", async (c) => c.json({ order: await orderOf(c.env.DB, c.req.param("id")) }));

/**
 * Newest customers, or the ones that match: a phone or part of it, a plate, a name, the text of a QR code.
 * A plate finds only the customer it is linked to now.
 */
admin.get("/customers", async (c) => {
  const q = (c.req.query("q") ?? "").trim().slice(0, 100), db = c.env.DB, [at, id] = readCursor(c);
  const digits = latinDigits(q).replace(/[\s-]/g, ""), like = (text: string) => `%${text.replace(/[!%_]/g, "!$&")}%`;
  const { results } = await db.prepare(`SELECT u.id, u.full_name AS fullName, u.phone, u.created_at AS createdAt,
      (SELECT coalesce(sum(delta), 0) FROM loyalty_entries l WHERE l.user_id = u.id) AS stamps FROM users u
    WHERE u.role = 'customer' AND (u.created_at, u.id) < (?1, ?2) AND (?3 = '' OR u.phone = ?4 OR u.qr_token = ?3
      OR u.id = (SELECT user_id FROM vehicles WHERE plate_key = ?5 AND removed_at IS NULL)
      OR u.phone LIKE ?6 OR u.full_name LIKE ?7 ESCAPE '!')
    ORDER BY u.created_at DESC, u.id DESC LIMIT ?8`)
    .bind(at, id, q, normalizePhone(q) ?? "", plateKey(q) || "-", /^\d{4,}$/.test(digits) ? `%${digits.replace(/^0/, "")}%` : null,
      [...q].length >= 2 ? like(q) : null, LIST + 1).all<{ id: string; createdAt: number }>();
  const page = results.slice(0, LIST), last = page.at(-1);
  const cars = await carsOf(db, page.map((r) => r.id));
  return c.json({ items: page.map((r) => ({ ...r, vehicles: cars.get(r.id) ?? [] })),
    nextCursor: results.length > LIST ? `${last!.createdAt}_${last!.id}` : null });
});
async function carsOf(db: D1Database, users: string[]) {
  const { results } = await db.prepare(`SELECT ${VEHICLE}, user_id FROM vehicles WHERE removed_at IS NULL
    AND user_id IN (SELECT value FROM json_each(?)) ORDER BY created_at`).bind(JSON.stringify(users)).all<{ user_id: string }>();
  return Map.groupBy(results, (v) => v.user_id);
}
interface Person { id: string; fullName: string; phone: string; createdAt: number; hasAccount: number }
const personOf = async (db: D1Database, id: string) => {
  const person = await db.prepare(`SELECT id, full_name AS fullName, phone, created_at AS createdAt, password_hash IS NOT NULL AS hasAccount
    FROM users WHERE id = ? AND role = 'customer'`).bind(id).first<Person>();
  if (!person) throw new ApiError(404, "NOT_FOUND");
  return person;
};
admin.get("/customers/:id", async (c) => {
  const db = c.env.DB, person = await personOf(db, c.req.param("id"));
  const [cars, loyalty, orders] = await Promise.all([carsOf(db, [person.id]), readLoyalty(db, person.id),
    readOrders(db, "o.user_id = ?", [person.id], "ORDER BY o.created_at DESC, o.id DESC LIMIT 20")]);
  return c.json({ customer: { ...person, hasAccount: person.hasAccount === 1, vehicles: cars.get(person.id) ?? [] }, loyalty, orders });
});

/** Someone new at the counter. They open the account itself later, with a code sent to this phone. */
admin.post("/customers", async (c) => {
  const input = await readInput(c), id = crypto.randomUUID();
  const { meta } = await c.env.DB.prepare(`INSERT INTO users (id, role, full_name, phone, qr_token) VALUES (?, 'customer', ?, ?, ?)
    ON CONFLICT(phone) DO NOTHING`).bind(id, readName(input), readPhone(input), crypto.randomUUID() + crypto.randomUUID()).run();
  if (!meta.changes) throw new ApiError(409, "PHONE_IN_USE", { field: "phone" });
  return c.json({ id }, 201);
});
/** The phone is where account codes go, so a new one ends the sessions and codes that came with the old. */
admin.put("/customers/:id", async (c) => {
  const input = await readInput(c), db = c.env.DB, before = await personOf(db, c.req.param("id"));
  const after = { fullName: readName(input), phone: readPhone(input) }, at = now(), moved = after.phone !== before.phone;
  try {
    await db.batch([
      db.prepare("UPDATE users SET full_name = ?, phone = ?, updated_at = ? WHERE id = ?").bind(after.fullName, after.phone, at, before.id),
      ...(moved ? [
        db.prepare("UPDATE sessions SET revoked_at = ? WHERE user_id = ? AND revoked_at IS NULL").bind(at, before.id),
        db.prepare(`UPDATE password_resets SET status = 'dismissed', code_hash = NULL, code_expires_at = NULL
          WHERE user_id = ? AND status IN ('requested','issued')`).bind(before.id),
      ] : []),
      audit(db, c.get("user").id, "customer.changed", "user", before.id, { before: { fullName: before.fullName, phone: before.phone }, after }),
    ]);
  } catch (error) {
    if (String(error).includes("users.phone")) throw new ApiError(409, "PHONE_IN_USE", { field: "phone" });
    throw error;
  }
  return c.body(null, 204);
});
admin.post("/customers/:id/vehicles", async (c) => {
  const { id } = await personOf(c.env.DB, c.req.param("id"));
  return c.json({ id: await insertVehicle(c.env.DB, id, readVehicle(await readInput(c))) }, 201);
});
admin.put("/customers/:id/vehicles/:car", async (c) => {
  const input = await readInput(c), { id, car } = c.req.param();
  await updateVehicle(c.env.DB, car, id, readVehicle(input));
  await audit(c.env.DB, c.get("user").id, "vehicle.changed", "vehicle", car, { after: input }).run();
  return c.body(null, 204);
});
admin.delete("/customers/:id/vehicles/:car", async (c) => {
  const { id, car } = c.req.param();
  await removeVehicle(c.env.DB, car, id);
  await audit(c.env.DB, c.get("user").id, "vehicle.removed", "vehicle", car).run();
  return c.body(null, 204);
});
admin.post("/customers/:id/loyalty", async (c) => {
  const input = await readInput(c), db = c.env.DB, { id } = await personOf(db, c.req.param("id"));
  const delta = readInt(input, "delta", -100, 100), reason = readText(input, "reason", 2, 200);
  if (!delta) throw new ApiError(400, "INVALID_INPUT", { field: "delta" });
  await once(c, input, (entry, record) => correctLoyalty(db, entry, record, id, delta, reason, c.get("user").id));
  return c.json({ loyalty: await readLoyalty(db, id) });
});

/** The counter: prices, free times, and the three ways an order starts there. */
admin.post("/quote", async (c) => {
  const input = await readInput(c), optional = (field: string) => readOptional(input, field, (i, f) => readText(i, f, 1, 64));
  return c.json(await quote(c.env.DB, { ...readBasket(input), classCode: optional("classCode") },
    { userId: optional("customerId"), at: readOptional(input, "start", (i, f) => readInt(i, f, 0, 1e10)) ?? now() }));
});
admin.get("/slots", (c) => readSlots(c, true));

const readWash = (input: Input) => ({
  userId: readText(input, "customerId", 1, 64), vehicleId: readText(input, "vehicleId", 1, 64), photoIds: [], basket: readBasket(input),
  expectedTotal: readInt(input, "expectedTotal", 0, 1e9),
});
admin.post("/walk-ins", async (c) => {
  const input = await readInput(c), db = c.env.DB, wash = readWash(input);
  const id = await once(c, input, (order, record) => walkIn(db, order, record, wash));
  return c.json({ order: await orderOf(db, id) }, 201);
});
admin.post("/bookings", async (c) => {
  const input = await readInput(c), db = c.env.DB, wash = readWash(input), start = readInt(input, "start", 0, 1e10);
  const id = await once(c, input, (order, record) => book(db, order, record, wash, start, true));
  return c.json({ order: await orderOf(db, id) }, 201);
});
/** Products handed over and paid for on the spot, with or without a customer's name. */
admin.post("/sales", async (c) => {
  const input = await readInput(c), db = c.env.DB, actor = c.get("user").id;
  const customerId = readOptional(input, "customerId", (i, f) => readText(i, f, 1, 64)), { products, coupon } = readBasket(input);
  const total = readInt(input, "expectedTotal", 0, 1e9), tendered = readInt(input, "tendered", 0, 1e9);
  if (tendered < total) throw new ApiError(400, "INVALID_INPUT", { field: "tendered" });
  if (customerId) await personOf(db, customerId);
  const id = await once(c, input, (order, record) => orderProducts(db, order, record, customerId, products, coupon, total, actor));
  // Sent again after a lost answer: the order may be there already, paid or not.
  if ((await orderOf(db, id)).status === "open") await pay(db, id, tendered, actor);
  return c.json({ order: await orderOf(db, id) }, 201);
});

admin.get("/plate-claims", async (c) => c.json({ items: await listClaims(c.env.DB) }));
admin.post("/plate-claims/:id/:decision{approve|reject}", async (c) => {
  await decideClaim(c.env.DB, c.req.param("id"), c.req.param("decision") === "approve", c.get("user").id);
  return c.body(null, 204);
});

admin.route("/", reports);
admin.route("/", shelf);
admin.route("/promotions", promotions);
admin.route("/campaigns", campaigns);
admin.route("/station", station);
