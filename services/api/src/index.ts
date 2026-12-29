import { Hono } from "hono";
import { cors } from "hono/cors";
import { etag } from "hono/etag";
import { secureHeaders } from "hono/secure-headers";
import { admin } from "./admin";
import { auth, me } from "./auth";
import { readCatalog } from "./catalog";
import { cleanUp } from "./cleanup";
import type { Env } from "./env";
import { ApiError, type App } from "./http";
import { media } from "./media";

export const app = new Hono<App>();

// The web apps live on other origins and show pictures from here. Nothing relies on cookies.
app.use(secureHeaders({ crossOriginResourcePolicy: "cross-origin" }));
app.use("/v1/*", cors({
  origin: (origin, c) => (c.env.ALLOWED_ORIGINS as string).split(",").includes(origin) ? origin : null,
  allowHeaders: ["Authorization", "Content-Type", "Idempotency-Key", "If-None-Match"],
  exposeHeaders: ["ETag", "Retry-After"],
  maxAge: 86400,
}));

app.get("/v1/health", async (c) => {
  await c.env.DB.prepare("SELECT 1 FROM station WHERE id = 1").first();
  return c.json({ status: "ok" }, 200, { "Cache-Control": "no-store" });
});

app.get("/v1/catalog", etag(), async (c) =>
  c.json(await readCatalog(c.env.DB), 200, { "Cache-Control": "public, max-age=60" }));

app.route("/v1/auth", auth);
app.route("/v1/me", me);
app.route("/v1/admin", admin);
app.route("/v1/media", media);

// Errors carry a stable code; the apps translate it. Internal details stay in the log.
app.notFound((c) => c.json({ error: { code: "NOT_FOUND" } }, 404));
app.onError((error, c) => {
  if (error instanceof ApiError) {
    const { field, retryAfter } = error.extra;
    return c.json({ error: { code: error.code, ...(field && { field }) } }, error.status,
      retryAfter ? { "Retry-After": String(retryAfter) } : {});
  }
  console.error(JSON.stringify({ path: c.req.path, message: error.message }));
  return c.json({ error: { code: "INTERNAL" } }, 500);
});

export default {
  fetch: app.fetch,
  scheduled: (_event, env) => cleanUp(env),
} satisfies ExportedHandler<Env>;
