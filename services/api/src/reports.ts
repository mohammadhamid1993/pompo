import { Hono, type Context } from "hono";
import { DAY, dayOf, dayStart, isoDay, weekdayOf } from "./calendar";
import { ApiError, DAY_PATTERN, now, PAGE, readCursor, type App } from "./http";

const MAX_DAYS = 366;
type Row = Record<string, string | number | null>;

/** Whole station days, both included. */
function readRange(c: Context<App>): [from: number, to: number] {
  const day = (field: string) => {
    const text = c.req.query(field) ?? "", value = DAY_PATTERN.test(text) ? Date.parse(text) / 1000 / DAY : NaN;
    if (!Number.isInteger(value) || isoDay(value) !== text) throw new ApiError(400, "INVALID_INPUT", { field });
    return value;
  };
  const from = day("from"), to = day("to");
  if (to < from || to - from >= MAX_DAYS) throw new ApiError(400, "INVALID_INPUT", { field: "to" });
  return [from, to];
}
const name = "json_object('ar', x.name_ar, 'en', x.name_en, 'ckb', x.name_ckb) AS name";
const named = (rows: Row[]) => rows.map((r) => ({ ...r, name: JSON.parse(String(r.name)) as unknown }));

export const reports = new Hono<App>();

/** Money counts on the day it was received, a wash on the day it was finished. No profit: costs are not recorded here. */
reports.get("/reports", async (c) => {
  const [from, to] = readRange(c), span = [dayStart(from), dayStart(to + 1)], db = c.env.DB;
  const paid = "FROM payments p JOIN orders o ON o.id = p.order_id WHERE p.received_at >= ? AND p.received_at < ?";
  const [totals, days, services, products, promotions, washes, cancelled] = await db.batch<Row>([
    db.prepare(`SELECT count(*) AS count, coalesce(sum(p.amount), 0) AS sales, coalesce(sum(o.subtotal), 0) AS subtotal,
      coalesce(sum(o.discount), 0) AS discount, coalesce(sum(o.free_wash_value > 0), 0) AS freeWashes,
      coalesce(sum(o.free_wash_value), 0) AS freeWashValue ${paid}`).bind(...span),
    db.prepare(`SELECT (p.received_at + 10800) / 86400 AS day, sum(p.amount) AS sales, count(*) AS count ${paid} GROUP BY 1`).bind(...span),
    ...(["service", "product"] as const).map((kind) => db.prepare(`SELECT ${name}, sum(i.quantity) AS quantity, sum(i.quantity * i.unit_price) AS amount
      FROM payments p JOIN order_items i ON i.order_id = p.order_id JOIN ${kind}s x ON x.id = i.${kind}_id
      WHERE p.received_at >= ? AND p.received_at < ? GROUP BY x.id ORDER BY amount DESC, x.id`).bind(...span)),
    db.prepare(`SELECT ${name}, x.code, count(*) AS quantity, sum(u.amount) AS amount FROM payments p JOIN promotion_uses u ON u.order_id = p.order_id
      JOIN promotions x ON x.id = u.promotion_id WHERE p.received_at >= ? AND p.received_at < ? GROUP BY x.id ORDER BY amount DESC, x.id`).bind(...span),
    db.prepare(`SELECT count(*) AS completed, coalesce(sum(source = 'walk_in'), 0) AS walkIns FROM wash_jobs
      WHERE status = 'completed' AND completed_at >= ? AND completed_at < ?`).bind(...span),
    db.prepare(`SELECT count(*) AS cancelled, coalesce(sum(cancel_reason IS 'no_show'), 0) AS noShows FROM wash_jobs
      WHERE status = 'cancelled' AND cancelled_at >= ? AND cancelled_at < ?`).bind(...span),
  ]);
  const byDay = new Map(days!.results.map((d) => [Number(d.day), d]));
  return c.json({
    ...totals!.results[0], ...washes!.results[0], ...cancelled!.results[0],
    days: Array.from({ length: to - from + 1 }, (_, i) => {
      const row = byDay.get(from + i);
      return { day: isoDay(from + i), sales: Number(row?.sales ?? 0), count: Number(row?.count ?? 0) };
    }),
    services: named(services!.results), products: named(products!.results), promotions: named(promotions!.results),
  });
});

/** What the manager opens the day with. The week starts on Saturday. */
reports.get("/overview", async (c) => {
  const db = c.env.DB, today = dayOf(now()), month = today - Number(isoDay(today).slice(8)) + 1;
  const week = today - (weekdayOf(today) + 1) % 7;
  const since = (day: number) => db.prepare(`SELECT (SELECT coalesce(sum(amount), 0) FROM payments WHERE received_at >= ?1) AS sales,
    (SELECT count(*) FROM wash_jobs WHERE status = 'completed' AND completed_at >= ?1) AS washes`).bind(dayStart(day));
  const [t, w, m, todo] = await db.batch<Record<string, number>>([since(today), since(week), since(month),
    db.prepare(`SELECT (SELECT count(*) FROM password_resets WHERE status IN ('requested','issued')) AS passwordResets,
      (SELECT count(*) FROM plate_claims WHERE status = 'open') AS plateClaims,
      (SELECT count(*) FROM products WHERE is_active = 1 AND stock <= low_stock_at) AS lowStock,
      (SELECT count(*) FROM orders o JOIN wash_jobs j ON j.id = o.job_id WHERE o.status = 'open' AND j.status = 'completed') AS unpaidWashes,
      (SELECT count(*) FROM orders WHERE status = 'open' AND job_id IS NULL) AS openOrders,
      (SELECT count(*) FROM wash_jobs WHERE status IN ('waiting','washing') AND slot_start < ?) AS inLane`).bind(dayStart(today + 1))]);
  return c.json({ today: t!.results[0], week: w!.results[0], month: m!.results[0], todo: todo!.results[0] });
});

/** The till: every receipt with its invoice, newest first. */
reports.get("/payments", async (c) => {
  const [from, to] = readRange(c), [at, id] = readCursor(c);
  const { results } = await c.env.DB.prepare(`SELECT p.id, p.amount, p.tendered, p.received_at AS at, o.id AS orderId, o.number AS orderNumber,
      n.number AS invoiceNumber, u.full_name AS customer
    FROM payments p JOIN orders o ON o.id = p.order_id JOIN invoices n ON n.order_id = o.id LEFT JOIN users u ON u.id = o.user_id
    WHERE p.received_at >= ? AND p.received_at < ? AND (p.received_at, p.id) < (?, ?) ORDER BY p.received_at DESC, p.id DESC LIMIT ?`)
    .bind(dayStart(from), dayStart(to + 1), at, id, PAGE + 1).all<{ id: string; at: number }>();
  const items = results.slice(0, PAGE), last = items.at(-1);
  return c.json({ items, nextCursor: results.length > PAGE ? `${last!.at}_${last!.id}` : null });
});

reports.get("/reviews", async (c) => {
  const [at, id] = readCursor(c), db = c.env.DB;
  const [list, stars] = await db.batch<Row>([
    db.prepare(`SELECT r.job_id AS id, r.stars, r.comment, r.created_at AS at, o.id AS orderId, u.full_name AS customer, v.make, v.model
      FROM reviews r JOIN orders o ON o.job_id = r.job_id JOIN users u ON u.id = r.user_id
      JOIN wash_jobs j ON j.id = r.job_id JOIN vehicles v ON v.id = j.vehicle_id
      WHERE (r.created_at, r.job_id) < (?, ?) ORDER BY r.created_at DESC, r.job_id DESC LIMIT ?`).bind(at, id, PAGE + 1),
    db.prepare("SELECT stars, count(*) AS n FROM reviews GROUP BY stars"),
  ]);
  const items = list!.results.slice(0, PAGE), last = items.at(-1);
  return c.json({ items, nextCursor: list!.results.length > PAGE ? `${last!.at}_${last!.id}` : null,
    stars: [1, 2, 3, 4, 5].map((s) => Number(stars!.results.find((r) => r.stars === s)?.n ?? 0)) });
});
