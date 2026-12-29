import type { Context } from "hono";
import { DAY, freeSlots, readStation } from "./calendar";
import type { Text3 } from "./catalog";
import { ApiError, now, type App, type Input } from "./http";
import { findDiscount, type Applied } from "./promotions";
import { changeLane, PARKED, readLane } from "./lane";
import { sha256 } from "./limits";

export const FREE_AFTER = 9;
/** Products ordered in the app wait this long at the station before they go back on the shelf. */
export const HOLD_DAYS = 3;
/** A full wash already contains these. */
export const INCLUDES: Record<string, string[]> = { full: ["exterior", "interior"] };
const MAX_LIVE_BOOKINGS = 5;

const uuid = () => crypto.randomUUID();
const invalid = (field: string) => new ApiError(400, "INVALID_INPUT", { field });

/** Turns what the database refused into the code the apps translate. Anything unexpected stays an error. */
export function refusal(error: unknown): unknown {
  const text = String(error);
  const code = ["SLOT_TAKEN", "NOT_ENOUGH_WASHES", "BAD_TRANSITION"].find((c) => text.includes(c));
  if (code) return new ApiError(409, code);
  // The last use of an offer went to someone else a moment ago: the price is asked again.
  if (text.includes("PROMOTION_UNAVAILABLE")) return new ApiError(409, "PRICE_CHANGED");
  if (text.includes("stock >= 0")) return new ApiError(409, "OUT_OF_STOCK");
  if (text.includes("wash_job_photos")) return invalid("photoIds");
  return error;
}

/**
 * Runs [work] at most once per Idempotency-Key, and returns the id of what it created. [work] adds [record] to its
 * own transaction, so the key and the thing it made exist together or not at all.
 */
export async function once(c: Context<App>, input: Input, work: (id: string, record: D1PreparedStatement) => Promise<unknown>) {
  const key = c.req.header("Idempotency-Key") ?? "", db = c.env.DB, actor = c.get("user").id;
  if (!/^[\w-]{16,64}$/.test(key)) throw invalid("Idempotency-Key");
  const hash = await sha256(`${c.req.path} ${JSON.stringify(input)}`);
  const earlier = async () => {
    const row = await db.prepare("SELECT request_hash, response_json FROM idempotency_keys WHERE actor_id = ? AND key = ?")
      .bind(actor, key).first<{ request_hash: string; response_json: string }>();
    if (row && row.request_hash !== hash) throw new ApiError(409, "KEY_REUSED");
    return row && (JSON.parse(row.response_json) as { id: string }).id;
  };
  const known = await earlier();
  if (known) return known;
  const id = uuid();
  try {
    await work(id, db.prepare("INSERT INTO idempotency_keys (actor_id, key, request_hash, response_status, response_json) VALUES (?, ?, ?, 201, ?)")
      .bind(actor, key, hash, JSON.stringify({ id })));
    return id;
  } catch (error) {
    // The same request, sent twice at once: the other one won.
    const other = await earlier();
    if (other) return other;
    throw refusal(error);
  }
}

export interface Basket { classCode: string | null; serviceIds: string[]; products: { id: string; quantity: number }[]; freeWash: boolean; coupon: string | null }
/** Whose order it is, and when the car comes. Both decide which offers count. */
export interface Occasion { userId: string | null; at: number }
interface Line { serviceId: string | null; productId: string | null; name: Text3; quantity: number; unitPrice: number; durationMin: number }
export interface Quote { lines: Line[]; durationMin: number; subtotal: number; discount: number; promotion: Applied | null; freeWashValue: number; total: number }

/** The only place a price is worked out. */
export async function quote(db: D1Database, basket: Basket, occasion: Occasion): Promise<Quote> {
  const included = basket.serviceIds.flatMap((id) => INCLUDES[id] ?? []);
  if (basket.serviceIds.some((id) => included.includes(id))) throw new ApiError(400, "SERVICE_INCLUDED");
  type Row = { id: string; name_ar: string; name_en: string; name_ckb: string; price: number; duration_min: number; is_wash: number; stock: number };
  const [services, products] = await db.batch<Row>([
    db.prepare(`SELECT s.id, name_ar, name_en, name_ckb, price, duration_min, is_wash FROM services s
      JOIN service_prices p ON p.service_id = s.id AND p.class_code = ?
      WHERE s.is_active = 1 AND s.id IN (SELECT value FROM json_each(?)) ORDER BY s.position`)
      .bind(basket.classCode, JSON.stringify(basket.serviceIds)),
    db.prepare(`SELECT id, name_ar, name_en, name_ckb, price, stock FROM products
      WHERE is_active = 1 AND id IN (SELECT value FROM json_each(?)) ORDER BY id`)
      .bind(JSON.stringify(basket.products.map((p) => p.id))),
  ]);
  if (services!.results.length !== basket.serviceIds.length) throw new ApiError(409, "SERVICE_UNAVAILABLE");
  if (products!.results.length !== basket.products.length) throw new ApiError(409, "OUT_OF_STOCK");
  const name = (r: Row) => ({ ar: r.name_ar, en: r.name_en, ckb: r.name_ckb });
  const lines: Line[] = [
    ...services!.results.map((r) => ({ serviceId: r.id, productId: null, name: name(r), quantity: 1, unitPrice: r.price, durationMin: r.duration_min })),
    ...products!.results.map((r) => {
      const quantity = basket.products.find((p) => p.id === r.id)!.quantity;
      if (quantity > r.stock) throw new ApiError(409, "OUT_OF_STOCK");
      return { serviceId: null, productId: r.id, name: name(r), quantity, unitPrice: r.price, durationMin: 0 };
    }),
  ];
  const wash = services!.results.filter((r) => r.is_wash === 1).sort((a, b) => b.price - a.price)[0];
  if (basket.freeWash && !wash) throw new ApiError(409, "NO_WASH_TO_FREE");
  const subtotal = lines.reduce((sum, l) => sum + l.unitPrice * l.quantity, 0);
  const free = basket.freeWash ? wash! : null, freeWashValue = free?.price ?? 0;
  const promotion = await findDiscount(db, { lines, freeServiceId: free?.id ?? null, payable: subtotal - freeWashValue, coupon: basket.coupon, ...occasion });
  const discount = promotion?.discount ?? 0;
  return { lines, durationMin: lines.reduce((sum, l) => sum + l.durationMin, 0), subtotal, discount, promotion, freeWashValue,
    total: subtotal - freeWashValue - discount };
}

const nextNumber = (db: D1Database, name: string) => db.prepare("UPDATE counters SET value = value + 1 WHERE name = ?").bind(name);
/** The order, its lines, and the stock they take. Stock is taken when the order is confirmed, not when it is paid. */
function orderStatements(db: D1Database, id: string, userId: string | null, jobId: string | null, q: Quote, at: number, actor = userId) {
  return [
    nextNumber(db, "order"),
    db.prepare(`INSERT INTO orders (id, number, user_id, job_id, subtotal, discount, promotion_id, free_wash_value, total, created_at)
      VALUES (?, (SELECT value FROM counters WHERE name = 'order'), ?, ?, ?, ?, ?, ?, ?, ?)`)
      .bind(id, userId, jobId, q.subtotal, q.discount, q.promotion?.id ?? null, q.freeWashValue, q.total, at),
    // Used from now on; cancelling gives the use back.
    ...(q.promotion ? [db.prepare("INSERT INTO promotion_uses (order_id, promotion_id, user_id, amount, used_at) VALUES (?, ?, ?, ?, ?)")
      .bind(id, q.promotion.id, userId, q.discount, at)] : []),
    ...q.lines.flatMap((l) => {
      const item = uuid();
      return [
        db.prepare("INSERT INTO order_items (id, order_id, service_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?, ?, ?)")
          .bind(item, id, l.serviceId, l.productId, l.quantity, l.unitPrice),
        ...(l.productId ? [db.prepare("INSERT INTO stock_movements (id, product_id, kind, delta, order_item_id, created_by) VALUES (?, ?, 'sale', ?, ?, ?)")
          .bind(uuid(), l.productId, -l.quantity, item, actor)] : []),
      ];
    }),
  ];
}

export interface Wash { userId: string; vehicleId: string; basket: Omit<Basket, "classCode">; photoIds: string[]; expectedTotal: number | null }
async function prepareWash(db: D1Database, wash: Wash, at: number) {
  const vehicle = await db.prepare("SELECT class_code FROM vehicles WHERE id = ? AND user_id = ? AND removed_at IS NULL")
    .bind(wash.vehicleId, wash.userId).first<{ class_code: string }>();
  if (!vehicle) throw invalid("vehicleId");
  if (!wash.basket.serviceIds.length) throw invalid("serviceIds");
  const q = await quote(db, { ...wash.basket, classCode: vehicle.class_code }, { userId: wash.userId, at });
  // The customer agreed to the total on the screen. If a price has changed since, they are asked again.
  if (wash.expectedTotal !== null && wash.expectedTotal !== q.total) throw new ApiError(409, "PRICE_CHANGED");
  return { q, classCode: vehicle.class_code };
}
function washStatements(db: D1Database, orderId: string, jobId: string, wash: Wash, classCode: string, q: Quote,
  source: "booking" | "walk_in", slot: number, at: number) {
  return [
    nextNumber(db, "booking"),
    db.prepare(`INSERT INTO wash_jobs (id, number, source, user_id, vehicle_id, class_code, slot_start, slot_end, promised_start, created_at, arrived_at)
      VALUES (?, (SELECT value FROM counters WHERE name = 'booking'), ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
      .bind(jobId, source, wash.userId, wash.vehicleId, classCode, slot, slot + q.durationMin * 60, slot, at, source === "walk_in" ? at : null),
    ...q.lines.filter((l) => l.serviceId).map((l) =>
      db.prepare("INSERT INTO wash_job_services VALUES (?, ?, ?, ?)").bind(jobId, l.serviceId, l.unitPrice, l.durationMin)),
    // A photo that is not this customer's selects nothing, and the NOT NULL refuses the whole booking.
    ...wash.photoIds.map((photo) => db.prepare(`INSERT INTO wash_job_photos VALUES (?, (SELECT id FROM media
      WHERE id = ? AND owner_id = ? AND purpose = 'wash_photo'))`).bind(jobId, photo, wash.userId)),
    ...orderStatements(db, orderId, wash.userId, jobId, q, at),
    ...(wash.basket.freeWash ? [db.prepare("INSERT INTO loyalty_entries (id, user_id, kind, delta, job_id) VALUES (?, ?, 'redeem', ?, ?)")
      .bind(uuid(), wash.userId, -FREE_AFTER, jobId)] : []),
  ];
}

export async function book(db: D1Database, orderId: string, record: D1PreparedStatement, wash: Wash, slot: number, byManager = false) {
  const at = now();
  const [{ q, classCode }, station, lane, live] = await Promise.all([
    prepareWash(db, wash, slot), readStation(db), readLane(db),
    db.prepare("SELECT count(*) AS n FROM wash_jobs WHERE user_id = ? AND status IN ('waiting','washing')").bind(wash.userId).first<number>("n"),
  ]);
  if (byManager) station.paused = false;
  if (station.paused) throw new ApiError(409, "BOOKINGS_PAUSED");
  if (!byManager && live! >= MAX_LIVE_BOOKINGS) throw new ApiError(409, "TOO_MANY_BOOKINGS");
  const free = freeSlots(station, lane.map((j) => [j.slot_start, j.slot_end] as const), q.durationMin, at);
  if (!free.some((d) => d.starts.includes(slot))) throw new ApiError(409, "SLOT_TAKEN");
  await db.batch([...washStatements(db, orderId, uuid(), wash, classCode, q, "booking", slot, at), record]);
}

/** A car standing at the station. It takes the first place the lane has. */
export async function walkIn(db: D1Database, orderId: string, record: D1PreparedStatement, wash: Wash) {
  const { q, classCode } = await prepareWash(db, wash, now()), id = uuid();
  await changeLane(db, (jobs, at) => {
    jobs.push({ id, source: "walk_in", status: "waiting", slot_start: PARKED, slot_end: PARKED + q.durationMin * 60,
      promised_start: at, arrived_at: at, moved_late_at: null, late_moves: 0 });
    return {
      before: washStatements(db, orderId, id, wash, classCode, q, "walk_in", PARKED, at),
      after: [db.prepare("UPDATE wash_jobs SET promised_start = slot_start WHERE id = ?").bind(id), record],
    };
  });
}

export async function orderProducts(db: D1Database, orderId: string, record: D1PreparedStatement, userId: string | null,
  products: Basket["products"], coupon: string | null, expectedTotal: number, actor = userId) {
  if (!products.length) throw invalid("products");
  const q = await quote(db, { classCode: null, serviceIds: [], products, freeWash: false, coupon }, { userId, at: now() });
  if (expectedTotal !== q.total) throw new ApiError(409, "PRICE_CHANGED");
  await db.batch([...orderStatements(db, orderId, userId, null, q, now(), actor), record]);
}

/**
 * Cancels an order and its wash, puts the products back and returns a used free wash. Every step looks at whether
 * the order is still open and the car still waiting, and those change last: a second cancel finds nothing to undo.
 */
export function cancelStatements(db: D1Database, target: { orderId: string } | { jobId: string }, by: "customer" | "admin",
  actor: string | null, at: number, reason: "no_show" | null = null): D1PreparedStatement[] {
  const [match, id] = "orderId" in target ? ["o.id = ?1", target.orderId] : ["o.job_id = ?1", target.jobId];
  const open = `FROM orders o LEFT JOIN wash_jobs j ON j.id = o.job_id
    WHERE ${match} AND o.status = 'open' AND (j.id IS NULL OR j.status = 'waiting')`;
  return [
    db.prepare(`DELETE FROM promotion_uses WHERE order_id IN (SELECT o.id ${open})`).bind(id),
    db.prepare(`INSERT INTO stock_movements (id, product_id, kind, delta, order_item_id, created_by)
      SELECT lower(hex(randomblob(16))), i.product_id, 'sale_return', i.quantity, i.id, ?2 FROM order_items i
      WHERE i.product_id IS NOT NULL AND i.order_id IN (SELECT o.id ${open})`).bind(id, actor),
    db.prepare(`INSERT INTO loyalty_entries (id, user_id, kind, delta, reason, created_by)
      SELECT lower(hex(randomblob(16))), l.user_id, 'correction', -l.delta, 'cancelled', coalesce(?2, l.user_id) FROM loyalty_entries l
      WHERE l.kind = 'redeem' AND l.job_id IN (SELECT o.job_id ${open})`).bind(id, actor),
    db.prepare(`UPDATE wash_jobs SET status = 'cancelled', cancelled_at = ?2, cancelled_by = ?3, cancel_reason = ?4
      WHERE id IN (SELECT o.job_id ${open})`).bind(id, at, by, reason),
    db.prepare(`UPDATE orders SET status = 'cancelled', closed_at = ?2 WHERE status = 'open' AND id IN (SELECT o.id FROM orders o
      LEFT JOIN wash_jobs j ON j.id = o.job_id WHERE ${match} AND (j.id IS NULL OR j.status = 'cancelled'))`).bind(id, at),
  ];
}

export async function cancelOrder(db: D1Database, orderId: string, by: "customer" | "admin", actor: string) {
  const row = await db.prepare("SELECT o.status, j.status AS wash FROM orders o LEFT JOIN wash_jobs j ON j.id = o.job_id WHERE o.id = ?")
    .bind(orderId).first<{ status: string; wash: string | null }>();
  if (row?.status === "cancelled") return;
  const results = await db.batch(cancelStatements(db, { orderId }, by, actor, now()));
  if (results.at(-1)!.meta.changes !== 1) throw new ApiError(409, "TOO_LATE_TO_CANCEL");
  if (row?.wash) await changeLane(db);
}

/** Cash at the counter: payment, invoice and loyalty stamp, all or nothing. A wash is paid for once it is finished. */
export async function pay(db: D1Database, orderId: string, tendered: number, admin: string) {
  const [order] = await readOrders(db, "o.id = ?", [orderId]);
  if (!order) throw new ApiError(404, "NOT_FOUND");
  if (order.status !== "open") throw new ApiError(409, order.status === "paid" ? "ALREADY_PAID" : "BAD_TRANSITION");
  if (order.wash && order.wash.status !== "completed") throw new ApiError(409, "WASH_NOT_COMPLETED");
  if (tendered < order.total) throw invalid("tendered");
  const at = now(), snapshot = {
    customer: order.customer && { fullName: order.customer.fullName, phone: order.customer.phone }, promotion: order.promotion, vehicle: order.wash?.vehicle ?? null, lines: order.lines,
    subtotal: order.subtotal, discount: order.discount, freeWashValue: order.freeWashValue, total: order.total, paidAt: at,
  };
  try {
    await db.batch([
      db.prepare("INSERT INTO payments (id, order_id, amount, tendered, received_by, received_at) VALUES (?, ?, ?, ?, ?, ?)")
        .bind(uuid(), orderId, order.total, tendered, admin, at),
      db.prepare("UPDATE orders SET status = 'paid', closed_at = ? WHERE id = ?").bind(at, orderId),
      nextNumber(db, "invoice"),
      db.prepare("INSERT INTO invoices (id, number, order_id, snapshot_json, issued_at) VALUES (?, (SELECT value FROM counters WHERE name = 'invoice'), ?, ?, ?)")
        .bind(uuid(), orderId, JSON.stringify(snapshot), at),
      // Nothing for the free wash itself, for a wash that cost nothing, or for polishing alone.
      db.prepare(`INSERT INTO loyalty_entries (id, user_id, kind, delta, job_id, created_by)
        SELECT ?, j.user_id, 'earn', 1, j.id, ? FROM orders o JOIN wash_jobs j ON j.id = o.job_id
        WHERE o.id = ? AND o.free_wash_value = 0 AND o.total > 0 AND EXISTS (SELECT 1 FROM wash_job_services w
          JOIN services s ON s.id = w.service_id WHERE w.job_id = j.id AND s.is_wash = 1)`).bind(uuid(), admin, orderId),
    ]);
  } catch (error) {
    if (/payments\.order_id|PAYMENT_MISMATCH/.test(String(error))) throw new ApiError(409, "ALREADY_PAID");
    throw error;
  }
}

type Row = Record<string, string | number | null>;
/** Orders as both apps see them: what was bought, and the wash it belongs to if there is one. */
export async function readOrders(db: D1Database, where: string, args: (string | number)[], tail = "") {
  const { results } = await db.prepare(`SELECT o.id, o.number, o.status, o.created_at, o.subtotal, o.discount, o.free_wash_value, o.total,
      u.id AS user_id, u.full_name, u.phone, m.code AS promotion_code, m.name_ar AS promotion_ar, m.name_en AS promotion_en, m.name_ckb AS promotion_ckb, n.number AS invoice_number, n.snapshot_json,
      j.id AS job_id, j.number AS job_number, j.source, j.status AS wash_status, j.slot_start, j.slot_end, j.promised_start,
      j.late_moves, j.arrived_at, j.started_at, j.completed_at, j.cancelled_by, j.cancel_reason,
      v.make, v.model, v.color, v.plate, j.class_code, r.stars, r.comment,
      (SELECT count(*) FROM wash_jobs a WHERE a.status IN ('waiting','washing') AND a.slot_start < j.slot_start
        AND a.slot_end > j.slot_start - (j.slot_start + 10800) % 86400) AS ahead,
      (SELECT json_group_array(media_id) FROM wash_job_photos p WHERE p.job_id = j.id) AS photos
    FROM orders o LEFT JOIN users u ON u.id = o.user_id LEFT JOIN promotions m ON m.id = o.promotion_id LEFT JOIN invoices n ON n.order_id = o.id
    LEFT JOIN wash_jobs j ON j.id = o.job_id LEFT JOIN vehicles v ON v.id = j.vehicle_id LEFT JOIN reviews r ON r.job_id = j.id
    WHERE ${where} ${tail}`).bind(...args).all<Row>();
  if (!results.length) return [];
  const { results: items } = await db.prepare(`SELECT i.order_id, i.quantity, i.unit_price, i.service_id, i.product_id,
      coalesce(s.name_ar, p.name_ar) AS ar, coalesce(s.name_en, p.name_en) AS en, coalesce(s.name_ckb, p.name_ckb) AS ckb
    FROM order_items i LEFT JOIN services s ON s.id = i.service_id LEFT JOIN products p ON p.id = i.product_id
    WHERE i.order_id IN (SELECT value FROM json_each(?)) ORDER BY i.product_id IS NOT NULL, s.position, p.id`)
    .bind(JSON.stringify(results.map((r) => r.id))).all<Row>();
  return results.map((o) => ({
    id: String(o.id), number: Number(o.number), status: o.status as "open" | "paid" | "cancelled", createdAt: Number(o.created_at),
    customer: o.user_id === null ? null : { id: String(o.user_id), fullName: String(o.full_name), phone: String(o.phone) },
    lines: items.filter((i) => i.order_id === o.id).map((i) => ({
      serviceId: i.service_id, productId: i.product_id,
      name: { ar: i.ar, en: i.en, ckb: i.ckb }, quantity: Number(i.quantity), unitPrice: Number(i.unit_price),
    })),
    promotion: o.promotion_ar === null ? null
      : { code: o.promotion_code, name: { ar: o.promotion_ar, en: o.promotion_en, ckb: o.promotion_ckb } },
    subtotal: Number(o.subtotal), discount: Number(o.discount), freeWashValue: Number(o.free_wash_value), total: Number(o.total),
    invoice: o.invoice_number === null ? null
      : { number: Number(o.invoice_number), ...JSON.parse(String(o.snapshot_json)) as Record<string, unknown> },
    wash: o.job_id === null ? null : {
      id: String(o.job_id), number: Number(o.job_number), source: o.source, status: o.wash_status as string,
      start: Number(o.slot_start), end: Number(o.slot_end), promisedStart: Number(o.promised_start), lateMoves: Number(o.late_moves),
      arrivedAt: o.arrived_at, startedAt: o.started_at, completedAt: o.completed_at,
      cancelledBy: o.cancelled_by, noShow: o.cancel_reason === "no_show", ahead: Number(o.ahead),
      vehicle: { make: o.make, model: o.model, color: o.color, plate: o.plate, classCode: o.class_code },
      photoIds: JSON.parse(String(o.photos)) as string[],
      review: o.stars === null ? null : { stars: Number(o.stars), comment: o.comment },
    },
  }));
}

/** Product orders nobody came for. */
export async function releaseHolds(db: D1Database) {
  const at = now();
  const { results } = await db.prepare("SELECT id FROM orders WHERE status = 'open' AND job_id IS NULL AND created_at < ? LIMIT 100")
    .bind(at - HOLD_DAYS * DAY).all<{ id: string }>();
  for (const { id } of results) await db.batch(cancelStatements(db, { orderId: id }, "admin", null, at));
}
