import { env } from "cloudflare:workers";
import { describe, expect, it } from "vitest";
import { app } from "../src/index";
import type { Catalog } from "../src/catalog";

const get = (path: string, headers: Record<string, string> = {}) => app.request(path, { headers }, env);

describe("public API", () => {
  it("reports health from the database", async () => {
    expect(await (await get("/v1/health")).json()).toEqual({ status: "ok" });
  });

  it("lists the six services and classes, with no price until the manager sets one", async () => {
    const before = await (await get("/v1/catalog")).json<Catalog>();
    expect(before.services).toHaveLength(6);
    expect(before.vehicleClasses).toHaveLength(6);
    expect(before.services.every((s) => Object.keys(s.prices).length === 0)).toBe(true);
    expect(before.station.hours).toEqual([]);

    await env.DB.prepare("INSERT INTO service_prices VALUES ('full','suv_small',30000,50)").run();
    const after = await (await get("/v1/catalog")).json<Catalog>();
    expect(after.services.find((s) => s.id === "full")!.prices).toEqual({ suv_small: { price: 30000, durationMin: 50 } });
  });

  it("hides a disabled service", async () => {
    await env.DB.prepare("UPDATE services SET is_active = 0 WHERE id = 'engine'").run();
    const catalog = await (await get("/v1/catalog")).json<Catalog>();
    expect(catalog.services.map((s) => s.id)).not.toContain("engine");
  });

  it("answers 304 when the catalog has not changed", async () => {
    const tag = (await get("/v1/catalog")).headers.get("ETag")!;
    expect((await get("/v1/catalog", { "If-None-Match": tag })).status).toBe(304);
  });

  it("allows only the configured web origins", async () => {
    expect((await get("/v1/health", { Origin: "http://localhost:5100" })).headers.get("Access-Control-Allow-Origin")).toBe("http://localhost:5100");
    expect((await get("/v1/health", { Origin: "https://evil.example" })).headers.get("Access-Control-Allow-Origin")).toBeNull();
  });

  it("returns a coded 404", async () => {
    const response = await get("/v1/nope");
    expect(response.status).toBe(404);
    expect(await response.json()).toEqual({ error: { code: "NOT_FOUND" } });
  });
});
