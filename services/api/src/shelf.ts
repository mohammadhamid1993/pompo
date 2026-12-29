import { Hono } from "hono";
import { audit } from "./audit";
import { text3 } from "./catalog";
import { ApiError, readFlag, readIds, readInput, readInt, readText, readText3, type App, type Input } from "./http";
import { once } from "./sales";

/** What the station sells: its services with their prices, and the products on the shelf. */
export const shelf = new Hono<App>();
type Row = Record<string, string | number | null>;
const invalid = (field: string) => new ApiError(400, "INVALID_INPUT", { field });

/** Each has a drawing in the apps. */
const ICONS = ["car", "seat", "drop", "engine", "star", "shield"];

shelf.get("/services", async (c) => {
  const db = c.env.DB;
  const [services, prices, pictures] = await db.batch<Row>([
    db.prepare("SELECT * FROM services ORDER BY position, id"), db.prepare("SELECT * FROM service_prices"),
    db.prepare("SELECT service_id, media_id FROM service_media ORDER BY position"),
  ]);
  return c.json({ items: services!.results.map((s) => ({
    id: s.id, position: s.position, icon: s.icon, name: text3(s, "name"), description: text3(s, "description"), active: s.is_active === 1, isWash: s.is_wash === 1,
    imageIds: pictures!.results.filter((p) => p.service_id === s.id).map((p) => p.media_id),
    prices: Object.fromEntries(prices!.results.filter((p) => p.service_id === s.id)
      .map((p) => [p.class_code, { price: p.price, durationMin: p.duration_min }])),
  })) });
});

async function saveService(db: D1Database, admin: string, id: string, input: Input, isNew: boolean) {
  const icon = readText(input, "icon", 1, 20);
  if (!ICONS.includes(icon)) throw invalid("icon");
  const prices = input.prices;
  if (typeof prices !== "object" || prices === null || Object.keys(prices).length > 20) throw invalid("prices");
  const priced = Object.entries(prices as Record<string, unknown>).map(([code, value]) => {
    if (typeof value !== "object" || value === null) throw invalid("prices");
    try { return [code, readInt(value as Input, "price", 0, 1e8), readInt(value as Input, "durationMin", 5, 720)] as const; } catch { throw invalid("prices"); }
  });
  const values = [readInt(input, "position", 0, 1000), icon, ...readText3(input, "name", 1, 80), ...readText3(input, "description", 0, 1000),
    readFlag(input, "active") ? 1 : 0, readFlag(input, "isWash") ? 1 : 0];
  const columns = ["position", "icon", "name_ar", "name_en", "name_ckb", "description_ar", "description_en", "description_ckb", "is_active", "is_wash"];
  if (!isNew && !await db.prepare("SELECT 1 FROM services WHERE id = ?").bind(id).first()) throw new ApiError(404, "NOT_FOUND");
  try {
    await db.batch([
      isNew ? db.prepare(`INSERT INTO services (${columns.join(", ")}, id) VALUES (${columns.map(() => "?").join(", ")}, ?)`).bind(...values, id)
        : db.prepare(`UPDATE services SET ${columns.map((n) => `${n} = ?`).join(", ")}, updated_at = unixepoch() WHERE id = ?`).bind(...values, id),
      db.prepare("DELETE FROM service_prices WHERE service_id = ?").bind(id),
      ...priced.map(([code, price, duration]) => db.prepare("INSERT INTO service_prices VALUES (?, ?, ?, ?)").bind(id, code, price, duration)),
      db.prepare("DELETE FROM service_media WHERE service_id = ?").bind(id),
      // A picture that is not a service's selects nothing, and the NOT NULL refuses the change.
      ...readIds(input, "imageIds", 5).map((image, i) =>
        db.prepare("INSERT INTO service_media VALUES (?, (SELECT id FROM media WHERE id = ? AND purpose = 'service'), ?)").bind(id, image, i)),
      audit(db, admin, isNew ? "service.created" : "service.changed", "service", id, { after: input }),
    ]);
  } catch (error) {
    if (String(error).includes("service_media")) throw invalid("imageIds");
    if (String(error).includes("FOREIGN KEY")) throw invalid("prices");
    throw error;
  }
}
shelf.post("/services", async (c) => {
  const id = crypto.randomUUID();
  await saveService(c.env.DB, c.get("user").id, id, await readInput(c), true);
  return c.json({ id }, 201);
});
shelf.put("/services/:id", async (c) => {
  await saveService(c.env.DB, c.get("user").id, c.req.param("id"), await readInput(c), false);
  return c.body(null, 204);
});

/** All products, hidden ones too, with the ones running out first. */
shelf.get("/products", async (c) => {
  const { results } = await c.env.DB.prepare(`SELECT *, stock <= low_stock_at AS is_low FROM products
    ORDER BY is_active DESC, is_low DESC, name_ar LIMIT 500`).all<Row>();
  return c.json({ items: results.map((p) => ({ id: p.id, name: text3(p, "name"), description: text3(p, "description"), category: p.category,
    price: p.price, stock: p.stock, lowStockAt: p.low_stock_at, isLow: p.is_low === 1, imageId: p.image_id, active: p.is_active === 1 })) });
});
async function saveProduct(db: D1Database, admin: string, id: string, input: Input, isNew: boolean) {
  const image = input.imageId == null ? null : readText(input, "imageId", 1, 64);
  if (image && !await db.prepare("SELECT 1 FROM media WHERE id = ? AND purpose = 'product'").bind(image).first()) throw invalid("imageId");
  const values = [...readText3(input, "name", 1, 80), ...readText3(input, "description", 0, 1000), readText(input, "category", 1, 40),
    readInt(input, "price", 0, 1e8), readInt(input, "lowStockAt", 0, 10000), image, readFlag(input, "active") ? 1 : 0];
  const columns = ["name_ar", "name_en", "name_ckb", "description_ar", "description_en", "description_ckb", "category", "price", "low_stock_at", "image_id", "is_active"];
  if (!isNew && !await db.prepare("SELECT 1 FROM products WHERE id = ?").bind(id).first()) throw new ApiError(404, "NOT_FOUND");
  await db.batch([
    isNew ? db.prepare(`INSERT INTO products (${columns.join(", ")}, id) VALUES (${columns.map(() => "?").join(", ")}, ?)`).bind(...values, id)
      : db.prepare(`UPDATE products SET ${columns.map((n) => `${n} = ?`).join(", ")}, updated_at = unixepoch() WHERE id = ?`).bind(...values, id),
    audit(db, admin, isNew ? "product.created" : "product.changed", "product", id, { after: input }),
  ]);
}
shelf.post("/products", async (c) => {
  const id = crypto.randomUUID();
  await saveProduct(c.env.DB, c.get("user").id, id, await readInput(c), true);
  return c.json({ id }, 201);
});
shelf.put("/products/:id", async (c) => {
  await saveProduct(c.env.DB, c.get("user").id, c.req.param("id"), await readInput(c), false);
  return c.body(null, 204);
});
/** A delivery adds; a correction adds or takes away, and has to say why. */
shelf.post("/products/:id/stock", async (c) => {
  const input = await readInput(c), db = c.env.DB, id = c.req.param("id");
  const reason = input.reason == null ? null : readText(input, "reason", 2, 200);
  const delta = readInt(input, "delta", reason ? -100000 : 1, 100000);
  if (delta === 0) throw invalid("delta");
  if (!await db.prepare("SELECT 1 FROM products WHERE id = ?").bind(id).first()) throw new ApiError(404, "NOT_FOUND");
  await once(c, input, (movement, record) => db.batch([
    db.prepare("INSERT INTO stock_movements (id, product_id, kind, delta, reason, created_by) VALUES (?, ?, ?, ?, ?, ?)")
      .bind(movement, id, reason ? "correction" : "restock", delta, reason, c.get("user").id), record]));
  return c.json({ stock: await db.prepare("SELECT stock FROM products WHERE id = ?").bind(id).first("stock") });
});
shelf.get("/products/:id/movements", async (c) => {
  const { results } = await c.env.DB.prepare(`SELECT m.kind, m.delta, m.reason, m.created_at AS at, o.number AS orderNumber FROM stock_movements m
    LEFT JOIN order_items i ON i.id = m.order_item_id LEFT JOIN orders o ON o.id = i.order_id
    WHERE m.product_id = ? ORDER BY m.created_at DESC, m.rowid DESC LIMIT 100`).bind(c.req.param("id")).all();
  return c.json({ items: results });
});
