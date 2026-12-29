import { Hono } from "hono";
import { requireUser } from "./auth";
import { ApiError, limitBody, now, readInput, readInt, readText, type App, type Input } from "./http";
import { latinDigits } from "./phone";

const MAX_VEHICLES = 10;
export const VEHICLE = "id, class_code AS classCode, make, model, year, color, plate";

/** What makes two spellings the same plate: digits, spaces, dashes and the letters that are typed in two ways. */
export const plateKey = (plate: string) => latinDigits(plate).normalize("NFKC").toUpperCase()
  .replace(/[أإآ]/g, "ا").replace(/[ىی]/g, "ي").replace(/ک/g, "ك").replace(/[^\p{L}\p{N}]/gu, "");

export interface Vehicle { classCode: string; make: string; model: string; year: number; color: string; plate: string; key: string }
export function readVehicle(input: Input): Vehicle {
  const plate = readText(input, "plate", 2, 24), key = plateKey(plate);
  if (key.length < 2 || key.length > 16 || !/\d/.test(key)) throw new ApiError(400, "INVALID_INPUT", { field: "plate" });
  return {
    classCode: readText(input, "classCode", 1, 20), make: readText(input, "make", 1, 40), model: readText(input, "model", 1, 40),
    year: readInt(input, "year", 1950, new Date().getUTCFullYear() + 1), color: readText(input, "color", 1, 30), plate, key,
  };
}

const insert = (db: D1Database, id: string, userId: string, v: Vehicle) =>
  db.prepare("INSERT INTO vehicles (id, user_id, class_code, make, model, year, color, plate, plate_key) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)")
    .bind(id, userId, v.classCode, v.make, v.model, v.year, v.color, v.plate, v.key);
function refused(error: unknown): unknown {
  const text = String(error);
  if (text.includes("vehicles.plate_key")) return new ApiError(409, "PLATE_TAKEN");
  if (text.includes("FOREIGN KEY")) return new ApiError(400, "INVALID_INPUT", { field: "classCode" });
  return error;
}
export async function insertVehicle(db: D1Database, userId: string, v: Vehicle): Promise<string> {
  const id = crypto.randomUUID();
  try { await insert(db, id, userId, v).run(); } catch (error) { throw refused(error); }
  return id;
}

export const vehicles = new Hono<App>();
vehicles.use(limitBody(16 * 1024), requireUser("customer"));

vehicles.get("/", async (c) => {
  const id = c.get("user").id;
  const [mine, claims] = await c.env.DB.batch([
    c.env.DB.prepare(`SELECT ${VEHICLE} FROM vehicles WHERE user_id = ? AND removed_at IS NULL ORDER BY created_at, id`).bind(id),
    c.env.DB.prepare("SELECT details_json ->> 'plate' AS plate FROM plate_claims WHERE claimant_id = ? AND status = 'open'").bind(id),
  ]);
  return c.json({ vehicles: mine!.results, openClaims: claims!.results.map((r) => (r as { plate: string }).plate) });
});

/** A plate linked to someone else is never taken over here: it becomes a claim, and the manager looks at the car's papers. */
vehicles.post("/", async (c) => {
  const vehicle = readVehicle(await readInput(c)), db = c.env.DB, userId = c.get("user").id;
  const [count, owner] = await db.batch<{ n: number; id: string; user_id: string }>([
    db.prepare(`SELECT (SELECT count(*) FROM vehicles WHERE user_id = ?1 AND removed_at IS NULL)
      + (SELECT count(*) FROM plate_claims WHERE claimant_id = ?1 AND status = 'open') AS n`).bind(userId),
    db.prepare("SELECT id, user_id FROM vehicles WHERE plate_key = ? AND removed_at IS NULL").bind(vehicle.key),
  ]);
  const linked = owner!.results[0];
  if (linked?.user_id === userId) throw new ApiError(409, "PLATE_YOURS");
  if (count!.results[0]!.n >= MAX_VEHICLES) throw new ApiError(409, "TOO_MANY_VEHICLES");
  if (!linked) return c.json({ id: await insertVehicle(db, userId, vehicle), claimed: false }, 201);
  if (!await db.prepare("SELECT 1 FROM vehicle_classes WHERE code = ?").bind(vehicle.classCode).first())
    throw new ApiError(400, "INVALID_INPUT", { field: "classCode" });
  await db.prepare(`INSERT INTO plate_claims (id, plate_key, claimant_id, vehicle_id, details_json) VALUES (?, ?, ?, ?, ?)
    ON CONFLICT DO NOTHING`).bind(crypto.randomUUID(), vehicle.key, userId, linked.id, JSON.stringify(vehicle)).run();
  return c.json({ id: null, claimed: true }, 202);
});

/** A car in the queue keeps its details until it is done, so the station washes what it priced. */
const busy = "EXISTS (SELECT 1 FROM wash_jobs j WHERE j.vehicle_id = vehicles.id AND j.status IN ('waiting','washing'))";
async function explain(db: D1Database, id: string, userId: string): Promise<never> {
  const row = await db.prepare("SELECT 1 FROM vehicles WHERE id = ? AND user_id = ? AND removed_at IS NULL").bind(id, userId).first();
  throw row ? new ApiError(409, "VEHICLE_BUSY") : new ApiError(404, "NOT_FOUND");
}
export async function updateVehicle(db: D1Database, id: string, userId: string, v: Vehicle) {
  let changes: number;
  try {
    changes = (await db.prepare(`UPDATE vehicles SET class_code = ?, make = ?, model = ?, year = ?, color = ?, plate = ?, plate_key = ?
      WHERE id = ? AND user_id = ? AND removed_at IS NULL AND NOT ${busy}`)
      .bind(v.classCode, v.make, v.model, v.year, v.color, v.plate, v.key, id, userId).run()).meta.changes;
  } catch (error) { throw refused(error); }
  if (!changes) await explain(db, id, userId);
}
export async function removeVehicle(db: D1Database, id: string, userId: string) {
  const { meta } = await db.prepare(`UPDATE vehicles SET removed_at = ? WHERE id = ? AND user_id = ? AND removed_at IS NULL AND NOT ${busy}`)
    .bind(now(), id, userId).run();
  if (!meta.changes) await explain(db, id, userId);
}
vehicles.put("/:id", async (c) => {
  await updateVehicle(c.env.DB, c.req.param("id"), c.get("user").id, readVehicle(await readInput(c)));
  return c.body(null, 204);
});
vehicles.delete("/:id", async (c) => {
  await removeVehicle(c.env.DB, c.req.param("id"), c.get("user").id);
  return c.body(null, 204);
});

export async function listClaims(db: D1Database) {
  const { results } = await db.prepare(`SELECT c.id, c.details_json, c.created_at, a.full_name AS a_name, a.phone AS a_phone,
      o.full_name AS o_name, o.phone AS o_phone, v.make, v.model, v.color, v.removed_at
    FROM plate_claims c JOIN users a ON a.id = c.claimant_id JOIN vehicles v ON v.id = c.vehicle_id JOIN users o ON o.id = v.user_id
    WHERE c.status = 'open' ORDER BY c.created_at LIMIT 100`).all<Record<string, string | number | null>>();
  return results.map((r) => ({
    id: r.id, createdAt: r.created_at, claimed: JSON.parse(String(r.details_json)) as Vehicle,
    claimant: { fullName: r.a_name, phone: r.a_phone },
    linkedTo: { fullName: r.o_name, phone: r.o_phone, make: r.make, model: r.model, color: r.color },
  }));
}

/** Approving moves the plate: the old link ends and the claimant gets the car they described. History stays with the old owner. */
export async function decideClaim(db: D1Database, id: string, approve: boolean, admin: string) {
  const claim = await db.prepare("SELECT claimant_id, plate_key, details_json FROM plate_claims WHERE id = ? AND status = 'open'")
    .bind(id).first<{ claimant_id: string; plate_key: string; details_json: string }>();
  if (!claim) throw new ApiError(404, "NOT_FOUND");
  const at = now();
  await db.batch([
    ...(approve ? [
      db.prepare("UPDATE vehicles SET removed_at = ? WHERE plate_key = ? AND removed_at IS NULL").bind(at, claim.plate_key),
      insert(db, crypto.randomUUID(), claim.claimant_id, JSON.parse(claim.details_json) as Vehicle),
      // Anyone else who claimed the same plate starts again, against its new owner.
      db.prepare("UPDATE plate_claims SET status = 'rejected', decided_at = ? WHERE plate_key = ? AND status = 'open' AND id <> ?").bind(at, claim.plate_key, id),
    ] : []),
    db.prepare("UPDATE plate_claims SET status = ?, decided_at = ? WHERE id = ?").bind(approve ? "approved" : "rejected", at, id),
    db.prepare("INSERT INTO audit_log (actor_id, action, entity, entity_id, after_json) VALUES (?, ?, 'plate_claim', ?, ?)")
      .bind(admin, approve ? "plate_claim.approved" : "plate_claim.rejected", id, claim.details_json),
  ]);
}
