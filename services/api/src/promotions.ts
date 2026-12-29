import { Hono } from "hono";
import { audit } from "./audit";
import { dayOf, weekdayOf } from "./calendar";
import type { Text3 } from "./catalog";
import { ApiError, now, readFlag, readIds, readInput, readInt, readOptional, readText, readText3, type App, type Input } from "./http";
import { latinDigits } from "./phone";

/** The smallest note in use: a percentage never leaves a total nobody can pay in cash. Rounded in the customer's favour. */
const NOTE = 250;

export interface Discounted { serviceId: string | null; productId: string | null; quantity: number; unitPrice: number }
interface Row {
  id: string; code: string | null; name_ar: string; name_en: string; name_ckb: string; kind: "percent" | "amount"; value: number;
  weekday: number | null; starts_at: number | null; ends_at: number | null; max_uses: number | null; max_uses_per_user: number | null;
  min_total: number; applies_to: "all" | "services" | "products" | "selected"; is_active: number;
  targets: string; uses: number; mine: number;
}
export interface Applied { id: string; name: Text3; code: string | null; discount: number }

const SELECT = `SELECT p.*, (SELECT json_group_array(coalesce(service_id, product_id)) FROM promotion_targets t WHERE t.promotion_id = p.id) AS targets,
  (SELECT count(*) FROM promotion_uses u WHERE u.promotion_id = p.id) AS uses`;
const LIVE = "p.is_active = 1 AND (p.starts_at IS NULL OR p.starts_at <= ?1) AND (p.ends_at IS NULL OR p.ends_at > ?1)";
const name = (r: Row): Text3 => ({ ar: r.name_ar, en: r.name_en, ckb: r.name_ckb });

function discountOf(p: Row, lines: readonly Discounted[], freeServiceId: string | null): number {
  const targets = JSON.parse(p.targets) as string[];
  const base = lines.filter((l) => l.serviceId === null || l.serviceId !== freeServiceId)
    .filter((l) => p.applies_to === "all" || (p.applies_to === "services" && l.serviceId) || (p.applies_to === "products" && l.productId)
      || (p.applies_to === "selected" && targets.includes((l.serviceId ?? l.productId)!)))
    .reduce((sum, l) => sum + l.unitPrice * l.quantity, 0);
  return Math.min(base, p.kind === "amount" ? p.value : Math.ceil(base * p.value / 100 / NOTE) * NOTE);
}

/**
 * The one discount an order gets: the coupon, or the station's own offer when that is worth more. A coupon that
 * cannot be used is refused with the reason, never dropped in silence. [day] is the day of the wash.
 */
export async function findDiscount(db: D1Database, order: {
  lines: readonly Discounted[]; freeServiceId: string | null; payable: number; coupon: string | null; userId: string | null; at: number;
}): Promise<Applied | null> {
  const { results } = await db.prepare(`${SELECT}, (SELECT count(*) FROM promotion_uses u WHERE u.promotion_id = p.id AND u.user_id = ?3) AS mine
    FROM promotions p WHERE ${LIVE} AND (p.code IS NULL OR p.code = ?2)`).bind(now(), order.coupon, order.userId).all<Row>();
  const refused = (code: string) => new ApiError(409, code, { field: "coupon" });
  const weekday = weekdayOf(dayOf(order.at));
  let best: Applied | null = null;
  for (const p of results) {
    const problem = p.weekday !== null && p.weekday !== weekday ? "COUPON_WRONG_DAY"
      : p.max_uses !== null && p.uses >= p.max_uses ? "COUPON_USED"
      : p.max_uses_per_user !== null && (order.userId === null || p.mine >= p.max_uses_per_user) ? "COUPON_USED"
      : order.payable < p.min_total ? "COUPON_MINIMUM" : null;
    const discount = problem ? 0 : discountOf(p, order.lines, order.freeServiceId);
    if (p.code && !discount) throw refused(problem ?? "COUPON_NOT_FOR_THIS");
    if (discount > (best?.discount ?? 0)) best = { id: p.id, name: name(p), code: p.code, discount };
  }
  if (order.coupon && !results.some((p) => p.code)) throw refused("COUPON_INVALID");
  return best;
}

export const readCoupon = (input: Input): string | null => {
  const code = readOptional(input, "coupon", (i, f) => readText(i, f, 0, 40));
  return code ? latinDigits(code).toUpperCase().replace(/\s/g, "") : null;
};

const view = (r: Row) => ({
  id: r.id, code: r.code, name: name(r), kind: r.kind, value: r.value, weekday: r.weekday, startsAt: r.starts_at, endsAt: r.ends_at,
  maxUses: r.max_uses, maxUsesPerUser: r.max_uses_per_user, minTotal: r.min_total, appliesTo: r.applies_to,
  targets: JSON.parse(r.targets) as string[],
});
/** What everyone may see before signing in. Coupons are not listed: they are given out by the station. */
export async function readOffers(db: D1Database) {
  const { results } = await db.prepare(`${SELECT} FROM promotions p WHERE ${LIVE} AND p.code IS NULL ORDER BY p.created_at DESC`).bind(now()).all<Row>();
  return results.filter((r) => r.max_uses === null || r.uses < r.max_uses).map(view);
}

function readPromotion(input: Input) {
  const kind = readText(input, "kind", 1, 10), appliesTo = readText(input, "appliesTo", 1, 10);
  if (kind !== "percent" && kind !== "amount") throw new ApiError(400, "INVALID_INPUT", { field: "kind" });
  if (!["all", "services", "products", "selected"].includes(appliesTo)) throw new ApiError(400, "INVALID_INPUT", { field: "appliesTo" });
  const code = readOptional(input, "code", (i, f) => latinDigits(readText(i, f, 3, 20)).toUpperCase());
  if (code && !/^[A-Z0-9-]+$/.test(code)) throw new ApiError(400, "INVALID_INPUT", { field: "code" });
  const time = (field: string) => readOptional(input, field, (i, f) => readInt(i, f, 0, 1e10));
  const [startsAt, endsAt] = [time("startsAt"), time("endsAt")];
  if (startsAt !== null && endsAt !== null && startsAt >= endsAt) throw new ApiError(400, "INVALID_INPUT", { field: "endsAt" });
  const targets = appliesTo === "selected" ? readIds(input, "targets", 100) : [];
  if (appliesTo === "selected" && !targets.length) throw new ApiError(400, "INVALID_INPUT", { field: "targets" });
  return {
    values: [code, ...readText3(input, "name", 1, 80), kind, readInt(input, "value", 1, kind === "percent" ? 100 : 1e8),
      readOptional(input, "weekday", (i, f) => readInt(i, f, 0, 6)), startsAt, endsAt,
      readOptional(input, "maxUses", (i, f) => readInt(i, f, 1, 1e6)), readOptional(input, "maxUsesPerUser", (i, f) => readInt(i, f, 1, 1e6)),
      readInt(input, "minTotal", 0, 1e8), appliesTo, readFlag(input, "active") ? 1 : 0],
    targets,
  };
}
const COLUMNS = ["code", "name_ar", "name_en", "name_ckb", "kind", "value", "weekday", "starts_at", "ends_at", "max_uses", "max_uses_per_user",
  "min_total", "applies_to", "is_active"];

export const promotions = new Hono<App>();
promotions.get("/", async (c) => {
  const { results } = await c.env.DB.prepare(`${SELECT} FROM promotions p ORDER BY p.is_active DESC, p.created_at DESC LIMIT 300`).all<Row>();
  return c.json({ items: results.map((r) => ({ ...view(r), active: r.is_active === 1, uses: r.uses })) });
});

async function save(db: D1Database, admin: string, id: string, input: Input, isNew: boolean) {
  const { values, targets } = readPromotion(input);
  try {
    const [saved] = await db.batch([
      isNew ? db.prepare(`INSERT INTO promotions (${COLUMNS.join(", ")}, id) VALUES (${COLUMNS.map(() => "?").join(", ")}, ?)`).bind(...values, id)
        : db.prepare(`UPDATE promotions SET ${COLUMNS.map((n) => `${n} = ?`).join(", ")} WHERE id = ?`).bind(...values, id),
      db.prepare("DELETE FROM promotion_targets WHERE promotion_id = ?").bind(id),
      // Neither a service nor a product: both columns stay empty and the CHECK refuses the whole change.
      ...targets.map((t) => db.prepare(`INSERT INTO promotion_targets
        SELECT p.id, (SELECT id FROM services WHERE id = ?1), (SELECT id FROM products WHERE id = ?1) FROM promotions p WHERE p.id = ?2`).bind(t, id)),
      audit(db, admin, isNew ? "promotion.created" : "promotion.changed", "promotion", id, { after: input }),
    ]);
    if (!saved!.meta.changes) throw new ApiError(404, "NOT_FOUND");
  } catch (error) {
    if (String(error).includes("promotions.code")) throw new ApiError(409, "CODE_TAKEN", { field: "code" });
    if (String(error).includes("CHECK constraint")) throw new ApiError(400, "INVALID_INPUT", { field: "targets" });
    throw error;
  }
}
promotions.post("/", async (c) => {
  const id = crypto.randomUUID();
  await save(c.env.DB, c.get("user").id, id, await readInput(c), true);
  return c.json({ id }, 201);
});
/** Orders keep the discount they were given: a change is for new ones. */
promotions.put("/:id", async (c) => {
  await save(c.env.DB, c.get("user").id, c.req.param("id"), await readInput(c), false);
  return c.body(null, 204);
});
