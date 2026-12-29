import { Hono } from "hono";
import { cors } from "hono/cors";
import { etag } from "hono/etag";
import { secureHeaders } from "hono/secure-headers";
import { readCatalog } from "./catalog";
import type { Env } from "./env";

const app = new Hono<{ Bindings: Env }>();

app.use(secureHeaders());
app.use("/v1/*", cors({
  origin: (origin, c) => (c.env.ALLOWED_ORIGINS as string).split(",").includes(origin) ? origin : null,
  allowHeaders: ["Authorization", "Content-Type", "Idempotency-Key", "If-None-Match"],
  exposeHeaders: ["ETag"],
  maxAge: 86400,
}));

app.get("/v1/health", async (c) => {
  await c.env.DB.prepare("SELECT 1 FROM station WHERE id = 1").first();
  return c.json({ status: "ok" }, 200, { "Cache-Control": "no-store" });
});

app.get("/v1/catalog", etag(), async (c) =>
  c.json(await readCatalog(c.env.DB), 200, { "Cache-Control": "public, max-age=60" }));

// Errors carry a stable code; the apps translate it. Internal details stay in the log.
app.notFound((c) => c.json({ error: { code: "NOT_FOUND" } }, 404));
app.onError((error, c) => {
  console.error(JSON.stringify({ path: c.req.path, message: error.message }));
  return c.json({ error: { code: "INTERNAL" } }, 500);
});

export default app;
