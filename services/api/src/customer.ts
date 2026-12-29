import { Hono } from "hono";
import { requireUser } from "./auth";
import { freeSlots, readStation } from "./calendar";
import {
  ApiError, limitBody, now, PAGE, readCursor, readFlag, readIds, readInput, readInt, readProducts, readText, type App, type Input,
} from "./http";
import { readLane } from "./lane";
import { book, cancelOrder, FREE_AFTER, once, orderProducts, quote, readOrders } from "./sales";

const readBasket = (input: Input) =>
  ({ serviceIds: readIds(input, "serviceIds", 10), products: readProducts(input), freeWash: readFlag(input, "freeWash") });

export const customer = new Hono<App>();
customer.use(limitBody(16 * 1024));

/** Free times for these services on this size of car. Open to everyone: signing in comes with booking. */
customer.get("/slots", async (c) => {
  const serviceIds = readIds({ serviceIds: (c.req.query("services") ?? "").split(",").filter(Boolean) }, "serviceIds", 10);
  if (!serviceIds.length) throw new ApiError(400, "INVALID_INPUT", { field: "serviceIds" });
  const db = c.env.DB;
  const [{ durationMin }, station, lane] = await Promise.all([
    quote(db, { classCode: c.req.query("class") ?? "", serviceIds, products: [], freeWash: false }), readStation(db), readLane(db)]);
  return c.json({ durationMin, paused: station.paused,
    days: freeSlots(station, lane.map((j) => [j.slot_start, j.slot_end] as const), durationMin, now()) },
    200, { "Cache-Control": "no-store" });
});

const signedIn = requireUser("customer");

customer.post("/quote", signedIn, async (c) => {
  const input = await readInput(c);
  const classCode = input.classCode == null ? null : readText(input, "classCode", 1, 20);
  return c.json(await quote(c.env.DB, { ...readBasket(input), classCode }));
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
  const id = await once(c, input, (order, record) => book(db, order, record, wash, start));
  return c.json({ order: await mine(db, id, userId) }, 201);
});

customer.post("/orders", signedIn, async (c) => {
  const input = await readInput(c), db = c.env.DB, userId = c.get("user").id;
  const products = readProducts(input), total = readInt(input, "expectedTotal", 0, 1e9);
  const id = await once(c, input, async (order, record) => {
    const open = await db.prepare("SELECT count(*) AS n FROM orders WHERE user_id = ? AND status = 'open' AND job_id IS NULL").bind(userId).first<number>("n");
    if (open! >= 5) throw new ApiError(409, "TOO_MANY_ORDERS");
    await orderProducts(db, order, record, userId, products, total);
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
  const db = c.env.DB, id = c.get("user").id;
  const [balance, history] = await db.batch<Record<string, string | number | null>>([
    db.prepare("SELECT coalesce(sum(delta), 0) AS n FROM loyalty_entries WHERE user_id = ?").bind(id),
    db.prepare(`SELECT l.kind, l.delta, l.created_at AS at, v.make, v.model, v.plate,
        (SELECT json_group_array(json_object('ar', s.name_ar, 'en', s.name_en, 'ckb', s.name_ckb)) FROM wash_job_services w
          JOIN services s ON s.id = w.service_id WHERE w.job_id = l.job_id) AS services
      FROM loyalty_entries l LEFT JOIN wash_jobs j ON j.id = l.job_id LEFT JOIN vehicles v ON v.id = j.vehicle_id
      WHERE l.user_id = ? ORDER BY l.created_at DESC, l.rowid DESC LIMIT 50`).bind(id),
  ]);
  const stamps = Number(balance!.results[0]!.n);
  return c.json({ stamps, freeAfter: FREE_AFTER, freeWashes: Math.floor(stamps / FREE_AFTER),
    history: history!.results.map((h) => ({ ...h, services: JSON.parse(String(h.services)) as unknown })) });
});
