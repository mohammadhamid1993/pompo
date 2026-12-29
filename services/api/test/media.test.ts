import { env } from "cloudflare:workers";
import { beforeAll, describe, expect, it } from "vitest";
import { cleanUp } from "../src/cleanup";
import { MAX_BYTES } from "../src/media";
import { adminSession, call, errorOf, register, type Session } from "./helpers";

const WEBP = new Uint8Array([0x52, 0x49, 0x46, 0x46, 4, 0, 0, 0, 0x57, 0x45, 0x42, 0x50, 1, 2, 3]);
const JPEG = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
const upload = (purpose: string, body: Uint8Array | string, token?: string, headers = {}) =>
  call("POST", `/v1/media?purpose=${purpose}`, { body, token, headers });
const idOf = async (response: Response) => (await response.json<{ id: string }>()).id;

describe("pictures", () => {
  let admin: Session, customer: Session;
  beforeAll(async () => { [admin, customer] = [await adminSession(), await register()]; });

  it("publishes the manager's service picture, unchanged and cacheable", async () => {
    const response = await call("GET", `/v1/media/${await idOf(await upload("service", WEBP, admin.token))}`);
    expect(response.headers.get("Content-Type")).toBe("image/webp");
    expect(response.headers.get("Cache-Control")).toContain("immutable");
    expect(response.headers.get("X-Content-Type-Options")).toBe("nosniff");
    expect(response.headers.get("Cross-Origin-Resource-Policy")).toBe("cross-origin");
    expect(new Uint8Array(await response.arrayBuffer())).toEqual(WEBP);
  });

  it("shows a car photo only to its owner and the manager", async () => {
    const path = `/v1/media/${await idOf(await upload("wash_photo", JPEG, customer.token))}`;
    const stranger = await register();
    expect(await errorOf(await call("GET", path))).toEqual([404, "NOT_FOUND"]);
    expect(await errorOf(await call("GET", path, { token: stranger.token }))).toEqual([404, "NOT_FOUND"]);
    for (const { token } of [customer, admin]) {
      const response = await call("GET", path, { token });
      expect(response.status).toBe(200);
      expect(response.headers.get("Cache-Control")).toBe("private, no-store");
      await response.arrayBuffer();
    }
  });

  it("refuses strangers, and customers uploading shop pictures", async () => {
    expect(await errorOf(await upload("wash_photo", JPEG))).toEqual([401, "UNAUTHENTICATED"]);
    expect(await errorOf(await upload("service", JPEG, customer.token))).toEqual([403, "FORBIDDEN"]);
    expect(await errorOf(await upload("other", JPEG, admin.token))).toEqual([400, "INVALID_INPUT"]);
  });

  it("judges the file by its content and size, not by what the sender says", async () => {
    expect(await errorOf(await upload("wash_photo", "<svg onload=alert(1)>", customer.token, { "Content-Type": "image/png" })))
      .toEqual([415, "NOT_AN_IMAGE"]);
    const big = new Uint8Array(MAX_BYTES + 1);
    big.set(JPEG);
    expect(await errorOf(await upload("wash_photo", big, customer.token))).toEqual([413, "TOO_LARGE"]);
  });

  it("limits how many a customer uploads in a day", async () => {
    const { token } = await register();
    for (let i = 0; i < 40; i++) expect((await upload("wash_photo", JPEG, token)).status).toBe(201);
    expect(await errorOf(await upload("wash_photo", JPEG, token))).toEqual([429, "RATE_LIMITED"]);
  });

  it("cleans up abandoned pictures and dead sessions at night, and nothing else", async () => {
    const [abandoned, recent, service] = [
      await idOf(await upload("wash_photo", JPEG, customer.token)), await idOf(await upload("wash_photo", JPEG, customer.token)),
      await idOf(await upload("service", JPEG, admin.token))];
    await env.DB.prepare("UPDATE media SET created_at = 1 WHERE id IN (?, ?)").bind(abandoned, service).run();
    await env.DB.prepare("INSERT INTO service_media VALUES ('full', ?, 0)").bind(service).run();
    const gone = await register();
    await env.DB.prepare("UPDATE sessions SET expires_at = 1 WHERE user_id = ?").bind(gone.user.id).run();
    await cleanUp(env);
    expect(await env.MEDIA.head(`wash_photo/${abandoned}`)).toBeNull();
    expect(await env.MEDIA.head(`wash_photo/${recent}`)).not.toBeNull();
    expect(await env.MEDIA.head(`service/${service}`)).not.toBeNull();
    const count = (user: string) => env.DB.prepare("SELECT count(*) AS n FROM sessions WHERE user_id = ?").bind(user).first("n");
    expect(await count(gone.user.id)).toBe(0);
    expect(await count(customer.user.id)).toBe(1);
  });
});
