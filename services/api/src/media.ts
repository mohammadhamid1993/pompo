import { Hono } from "hono";
import { findSession, requireUser } from "./auth";
import { ApiError, limitBody, type App } from "./http";
import { takeAttempt } from "./limits";

/** Matches the CHECK on media.bytes. */
export const MAX_BYTES = 5 * 1024 * 1024;

/** From the file's own first bytes. What the sender claims is ignored. */
function imageType(b: Uint8Array): "image/webp" | "image/jpeg" | "image/png" | null {
  const at = (offset: number, ...bytes: number[]) => bytes.every((v, i) => b[offset + i] === v);
  if (at(0, 0xff, 0xd8, 0xff)) return "image/jpeg";
  if (at(0, 0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a)) return "image/png";
  if (at(0, 0x52, 0x49, 0x46, 0x46) && at(8, 0x57, 0x45, 0x42, 0x50)) return "image/webp";
  return null;
}

export const media = new Hono<App>();

/** The body is the image itself. Customers may only add photos of their car. */
media.post("/", requireUser(), limitBody(MAX_BYTES), async (c) => {
  const user = c.get("user"), purpose = c.req.query("purpose") ?? "";
  if (!["service", "product", "wash_photo"].includes(purpose)) throw new ApiError(400, "INVALID_INPUT", { field: "purpose" });
  if (user.role !== "admin") {
    if (purpose !== "wash_photo") throw new ApiError(403, "FORBIDDEN");
    await takeAttempt(c.env.DB, [{ key: `upload:${user.id}`, max: 40, seconds: 86400 }]);
  }
  const bytes = new Uint8Array(await c.req.arrayBuffer());
  const type = imageType(bytes);
  if (!type) throw new ApiError(415, "NOT_AN_IMAGE");

  const id = crypto.randomUUID(), key = `${purpose}/${id}`;
  await c.env.MEDIA.put(key, bytes, { httpMetadata: { contentType: type } });
  try {
    await c.env.DB.prepare("INSERT INTO media (id, r2_key, owner_id, purpose, content_type, bytes) VALUES (?, ?, ?, ?, ?, ?)")
      .bind(id, key, user.id, purpose, type, bytes.length).run();
  } catch (error) {
    await c.env.MEDIA.delete(key);
    throw error;
  }
  return c.json({ id, contentType: type, bytes: bytes.length }, 201);
});

/** Service and product pictures are public. A car's photo is for its owner and the manager; others get a 404. */
media.get("/:id", async (c) => {
  const row = await c.env.DB.prepare("SELECT r2_key, owner_id, purpose, content_type FROM media WHERE id = ?")
    .bind(c.req.param("id")).first<{ r2_key: string; owner_id: string | null; purpose: string; content_type: string }>();
  const open = row !== null && row.purpose !== "wash_photo";
  if (row && !open) {
    const user = await findSession(c);
    if (!user || (user.role !== "admin" && user.id !== row.owner_id)) throw new ApiError(404, "NOT_FOUND");
  }
  const file = row && await c.env.MEDIA.get(row.r2_key);
  if (!row || !file) throw new ApiError(404, "NOT_FOUND");
  return c.body(file.body, 200, {
    "Content-Type": row.content_type,
    "Content-Length": String(file.size),
    // An id never changes its picture.
    "Cache-Control": open ? "public, max-age=31536000, immutable" : "private, no-store",
  });
});
