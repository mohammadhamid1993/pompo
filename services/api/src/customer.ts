import { Hono, type Context } from "hono";
import { requireUser } from "./auth";
import { freeSlots, readStation } from "./calendar";
import {
  ApiError, limitBody, now, PAGE, readCursor, readFlag, readIds, readInput, readInt, readOptional, readProducts, readText, type App, type Input,
} from "./http";
import { readLane } from "./lane";
import { takeAttempt } from "./limits";
import { readLoyalty } from "./loyalty";
import { readCoupon } from "./promotions";
import { book, cancelOrder, once, orderProducts, quote, readOrders } from "./sales";

export const readBasket = (input: Input) =>
  ({ serviceIds: readIds(input, "serviceIds", 10), products: readProducts(input), freeWash: readFlag(input, "freeWash"), coupon: readCoupon(input) });
/** Every try of a coupon counts, right or wrong, so codes cannot be guessed. */
const takeCoupon = async (db: D1Database, userId: string, coupon: string | null) => {
  if (coupon) await takeAttempt(db, [{ key: `coupon:${userId}`, max: 60, seconds: 3600 }]);
};

export const customer = new Hono<App>();
customer.use(limitBody(16 * 1024));

/** Free times for these services on this size of car. Open to everyone: signing in comes with booking. */
export async function readSlots(c: Context<App>, byManager = false) {
  const serviceIds = readIds({ serviceIds: (c.req.query("services") ?? "").split(",").filter(Boolean) }, "serviceIds", 10);
  if (!serviceIds.length) throw new ApiError(400, "INVALID_INPUT", { field: "serviceIds" });
  const db = c.env.DB;
  // Only the length is wanted here, so the day and the person do not matter.
  const [{ durationMin }, station, lane] = await Promise.all([
    quote(db, { classCode: c.req.query("class") ?? "", serviceIds, products: [], freeWash: false, coupon: null }, { userId: null, at: now() }), readStation(db), readLane(db)]);
  if (byManager) station.paused = false;
  return c.json({ durationMin, paused: station.paused,
    days: freeSlots(station, lane.map((j) => [j.slot_start, j.slot_end] as const), durationMin, now()) },
    200, { "Cache-Control": "no-store" });
}
customer.get("/slots", (c) => readSlots(c));

const signedIn = requireUser("customer");

customer.post("/quote", signedIn, async (c) => {
  const input = await readInput(c);
  const classCode = input.classCode == null ? null : readText(input, "classCode", 1, 20);
  const basket = readBasket(input), userId = c.get("user").id;
  await takeCoupon(c.env.DB, userId, basket.coupon);
  return c.json(await quote(c.env.DB, { ...basket, classCode }, { userId, at: readOptional(input, "start", (i, f) => readInt(i, f, 0, 1e10)) ?? now() }));
});

const mine = async (db: D1Database, id: string, userId: string) => {
  const [order] = await readOrders(db, "o.id = ? AND o.user_id = ?", [id, userId]);
  if (!order) throw new ApiError(404, "NOT_FOUND");
  return order;
};

customer.post("/bookings", signedIn, async (c) => {
  const input = await readInput(c), db = c.env.DB, userId = c.get("user").id, start = readInt(input, "start", 0, 1e10);
  const wash = {
    userId, vehicleId: readText(input, "vehicleId", 1, 64), basket: readBasket(input),
    photoIds: readIds(input, "photoIds", 6), expectedTotal: readInt(input, "expectedTotal", 0, 1e9),
  };
  await takeCoupon(db, userId, wash.basket.coupon);
  const id = await once(c, input, (order, record) => book(db, order, record, wash, start));
  return c.json({ order: await mine(db, id, userId) }, 201);
});

customer.post("/orders", signedIn, async (c) => {
  const input = await readInput(c), db = c.env.DB, userId = c.get("user").id;
  const products = readProducts(input), total = readInt(input, "expectedTotal", 0, 1e9), coupon = readCoupon(input);
  await takeCoupon(db, userId, coupon);
  const id = await once(c, input, async (order, record) => {
    const open = await db.prepare("SELECT count(*) AS n FROM orders WHERE user_id = ? AND status = 'open' AND job_id IS NULL").bind(userId).first<number>("n");
    if (open! >= 5) throw new ApiError(409, "TOO_MANY_ORDERS");
    await orderProducts(db, order, record, userId, products, coupon, total);
  });
  return c.json({ order: await mine(db, id, userId) }, 201);
});

customer.get("/orders", signedIn, async (c) => {
  const [at, id] = readCursor(c);
  const orders = await readOrders(c.env.DB, "o.user_id = ? AND (o.created_at, o.id) < (?, ?)", [c.get("user").id, at, id],
    `ORDER BY o.created_at DESC, o.id DESC LIMIT ${PAGE + 1}`);
  const items = orders.slice(0, PAGE), last = items.at(-1);
  return c.json({ items, nextCursor: orders.length > PAGE ? `${last!.createdAt}_${last!.id}` : null });
});
customer.get("/orders/:id", signedIn, async (c) => c.json({ order: await mine(c.env.DB, c.req.param("id"), c.get("user").id) }));

customer.post("/orders/:id/cancel", signedIn, async (c) => {
  const db = c.env.DB, id = c.req.param("id"), userId = c.get("user").id;
  await mine(db, id, userId);
  await cancelOrder(db, id, "customer", userId);
  return c.json({ order: await mine(db, id, userId) });
});

customer.post("/orders/:id/review", signedIn, async (c) => {
  const input = await readInput(c), db = c.env.DB, id = c.req.param("id"), userId = c.get("user").id;
  const stars = readInt(input, "stars", 1, 5), comment = input.comment == null ? null : readText(input, "comment", 0, 1000) || null;
  const { wash } = await mine(db, id, userId);
  if (wash?.status !== "completed") throw new ApiError(409, "WASH_NOT_COMPLETED");
  const { meta } = await db.prepare("INSERT INTO reviews (job_id, user_id, stars, comment) VALUES (?, ?, ?, ?) ON CONFLICT DO NOTHING")
    .bind(wash.id, userId, stars, comment).run();
  if (!meta.changes) throw new ApiError(409, "ALREADY_REVIEWED");
  return c.json({ order: await mine(db, id, userId) }, 201);
});

customer.get("/loyalty", signedIn, async (c) => {
  const { history, ...card } = await readLoyalty(c.env.DB, c.get("user").id);
  // Why the station corrected something is its own note.
  return c.json({ ...card, history: history.map((h) => ({ ...h, reason: undefined })) });
});

customer.get("/notifications", signedIn, async (c) => {
  const [at, id] = readCursor(c), db = c.env.DB, userId = c.get("user").id;
  const [list, unread] = await db.batch<{ id: string; at: number; n: number }>([
    db.prepare(`SELECT id, title, body, created_at AS at, read_at IS NOT NULL AS isRead FROM notifications
      WHERE user_id = ? AND (created_at, id) < (?, ?) ORDER BY created_at DESC, id DESC LIMIT ?`).bind(userId, at, id, PAGE + 1),
    db.prepare("SELECT count(*) AS n FROM notifications WHERE user_id = ? AND read_at IS NULL").bind(userId),
  ]);
  const items = list!.results.slice(0, PAGE), last = items.at(-1);
  return c.json({ items: items.map((n) => ({ ...n, isRead: (n as unknown as { isRead: number }).isRead === 1 })), unread: unread!.results[0]!.n,
    nextCursor: list!.results.length > PAGE ? `${last!.at}_${last!.id}` : null });
});
customer.post("/notifications/read", signedIn, async (c) => {
  await c.env.DB.prepare("UPDATE notifications SET read_at = ? WHERE user_id = ? AND read_at IS NULL").bind(now(), c.get("user").id).run();
  return c.body(null, 204);
});
