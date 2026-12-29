import { env } from "cloudflare:workers";
import { beforeAll, describe, expect, it } from "vitest";
import { normalizePhone } from "../src/phone";
import { adminSession, call, errorOf, newPhone, PASSWORD, register, type Session } from "./helpers";

const login = (phone: string, password: string, path = "login", ip?: string) =>
  call("POST", `/v1/auth/${path}`, { body: { phone, password }, ip });
const me = (token: string) => call("GET", "/v1/me", { token });

describe("phone numbers", () => {
  it("reads every usual form as one number", () => {
    for (const form of ["07701234567", "7701234567", "9647701234567", "+964 770 123 4567", "00964-770-123-4567",
      "+96407701234567", "٠٧٧٠١٢٣٤٥٦٧", "۰۷۷۰۱۲۳۴۵۶۷"]) expect(normalizePhone(form), form).toBe("+9647701234567");
  });
  it("refuses what is not an Iraqi mobile", () => {
    for (const form of ["", "0770123456", "077012345678", "06701234567", "+14155550100", "07701234abc"])
      expect(normalizePhone(form), form).toBeNull();
  });
});

describe("accounts", () => {
  it("registers, signs in and signs out", async () => {
    const { token, user } = await register();
    expect(user).toMatchObject({ role: "customer", fullName: "Sara Ali", locale: "ar" });
    expect((await me(token)).status).toBe(200);

    const again = await (await login(user.phone.replace("+964", "0"), PASSWORD)).json<Session>();
    expect(again.user.id).toBe(user.id);
    expect((await call("POST", "/v1/auth/logout", { token })).status).toBe(204);
    expect(await errorOf(await me(token))).toEqual([401, "UNAUTHENTICATED"]);
    expect((await me(again.token)).status).toBe(200);
  });

  it("stores neither the password nor the token", async () => {
    const { token, user } = await register();
    const row = await env.DB.prepare(`SELECT password_hash, token_hash FROM users u JOIN sessions s ON s.user_id = u.id
      WHERE u.id = ?`).bind(user.id).first<{ password_hash: string; token_hash: string }>();
    expect(row!.password_hash).toMatch(/^scrypt\$16384\$8\$5\$/);
    expect(row!.token_hash).toMatch(/^[0-9a-f]{64}$/);
    expect(JSON.stringify(row)).not.toContain(token);
  });

  it("gives one phone to exactly one of several simultaneous registrations", async () => {
    const phone = newPhone();
    const results = await Promise.allSettled(Array.from({ length: 5 }, () => register(phone)));
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
  });

  it("does not hand a station-registered customer's account to whoever types their phone", async () => {
    const phone = newPhone();
    await env.DB.prepare("INSERT INTO users (id, role, full_name, phone, qr_token) VALUES (?, 'customer', 'Walk In', ?, ?)")
      .bind(crypto.randomUUID(), phone, crypto.randomUUID()).run();
    expect(await errorOf(await call("POST", "/v1/auth/register",
      { body: { fullName: "Someone", phone, password: PASSWORD, locale: "ar" } }))).toEqual([409, "PHONE_TAKEN"]);
    expect(await errorOf(await login(phone, PASSWORD))).toEqual([401, "BAD_CREDENTIALS"]);
  });

  it("answers the same for an unknown phone and a wrong password", async () => {
    const { user } = await register();
    const [wrong, unknown] = [await login(user.phone, "not-the-one"), await login(newPhone(), "not-the-one")];
    expect([wrong.status, await wrong.text()]).toEqual([unknown.status, await unknown.text()]);
  });

  it("names the field that is wrong", async () => {
    const good = { fullName: "Sara Ali", phone: "07701112233", password: PASSWORD, locale: "ar" };
    for (const [field, value] of Object.entries({ fullName: " ", phone: "123", password: "short", locale: "fr" })) {
      const response = await call("POST", "/v1/auth/register", { body: { ...good, [field]: value } });
      expect(response.status).toBe(400);
      expect(await response.json()).toEqual({ error: { code: "INVALID_INPUT", field } });
    }
    for (const body of ["not json", "[]", "null"])
      expect(await errorOf(await call("POST", "/v1/auth/login", { body }))).toEqual([400, "INVALID_INPUT"]);
    expect(await errorOf(await call("POST", "/v1/auth/login", { body: "x".repeat(20_000) }))).toEqual([413, "TOO_LARGE"]);
  });

  it("stops guessing after eight tries, without locking the customer out elsewhere", async () => {
    const { user } = await register();
    const ip = "203.0.113.9";
    for (let i = 0; i < 8; i++) expect((await login(user.phone, "guess-number", "login", ip)).status).toBe(401);
    const blocked = await login(user.phone, PASSWORD, "login", ip);
    expect(Number(blocked.headers.get("Retry-After"))).toBeGreaterThan(0);
    expect(await errorOf(blocked)).toEqual([429, "RATE_LIMITED"]);
    expect((await login(user.phone, PASSWORD)).status).toBe(200);
  });

  it("rejects expired sessions, and all sessions of a disabled account", async () => {
    const { token, user } = await register();
    await env.DB.prepare("UPDATE sessions SET expires_at = 1 WHERE user_id = ?").bind(user.id).run();
    expect((await me(token)).status).toBe(401);
    const { token: fresh } = await (await login(user.phone, PASSWORD)).json<Session>();
    await env.DB.prepare("UPDATE users SET is_active = 0 WHERE id = ?").bind(user.id).run();
    expect((await me(fresh)).status).toBe(401);
    expect((await login(user.phone, PASSWORD)).status).toBe(401);
  });

  it("extends a customer's session that is past half its life", async () => {
    const { token, user } = await register();
    const soon = Math.floor(Date.now() / 1000) + 1000;
    await env.DB.prepare("UPDATE sessions SET expires_at = ? WHERE user_id = ?").bind(soon, user.id).run();
    await me(token);
    const row = await env.DB.prepare("SELECT expires_at FROM sessions WHERE user_id = ?").bind(user.id).first<{ expires_at: number }>();
    expect(row!.expires_at).toBeGreaterThan(soon + 86400);
  });

  it("edits the name and language, and nothing else", async () => {
    const { token, user } = await register();
    const response = await call("PATCH", "/v1/me",
      { token, body: { fullName: "  Sara   Hassan ", locale: "ckb", role: "admin", phone: "07709999999" } });
    expect((await response.json<Session>()).user).toEqual({ ...user, fullName: "Sara Hassan", locale: "ckb" });
  });

  it("changes the password and ends the other sessions", async () => {
    const { token, user } = await register();
    const other = await (await login(user.phone, PASSWORD)).json<Session>();
    const change = (currentPassword: string) =>
      call("POST", "/v1/me/password", { token, body: { currentPassword, password: "a-new-password" } });
    expect(await errorOf(await change("wrong-password"))).toEqual([400, "WRONG_PASSWORD"]);
    expect((await change(PASSWORD)).status).toBe(204);
    expect((await me(token)).status).toBe(200);
    expect((await me(other.token)).status).toBe(401);
    expect((await login(user.phone, PASSWORD)).status).toBe(401);
    expect((await login(user.phone, "a-new-password")).status).toBe(200);
  });
});

describe("roles", () => {
  let admin: Session;
  beforeAll(async () => { admin = await adminSession(); });

  it("keeps every admin path from customers and strangers, existing or not", async () => {
    const { token } = await register();
    for (const [method, path] of [["GET", "/password-resets"], ["POST", "/password-resets/x/code"],
      ["POST", "/password-resets/x/dismiss"], ["GET", "/anything-added-later"]] as const) {
      expect(await errorOf(await call(method, `/v1/admin${path}`))).toEqual([401, "UNAUTHENTICATED"]);
      expect(await errorOf(await call(method, `/v1/admin${path}`, { token }))).toEqual([403, "FORBIDDEN"]);
    }
    expect((await call("GET", "/v1/admin/password-resets", { token: admin.token })).status).toBe(200);
  });

  it("gives each app only its own kind of account", async () => {
    const { user } = await register();
    expect(await errorOf(await login(user.phone, PASSWORD, "admin-login"))).toEqual([401, "BAD_CREDENTIALS"]);
    expect(await errorOf(await login(admin.user.phone, PASSWORD))).toEqual([401, "BAD_CREDENTIALS"]);
  });
});

describe("password recovery", () => {
  let admin: Session;
  beforeAll(async () => { admin = await adminSession(); });
  const request = (phone: string) => call("POST", "/v1/auth/password-reset", { body: { phone } });
  const confirm = (phone: string, code: string, password = "a-new-password") =>
    call("POST", "/v1/auth/password-reset/confirm", { body: { phone, code, password } });
  const inbox = async () => {
    const items: { id: string; status: string; customer: { phone: string } }[] = [];
    let cursor: string | null = "";
    while (cursor !== null) {
      const page: { items: typeof items; nextCursor: string | null } =
        await (await call("GET", `/v1/admin/password-resets?cursor=${cursor}`, { token: admin.token })).json();
      items.push(...page.items);
      cursor = page.nextCursor;
    }
    return items;
  };
  const openFor = async (phone: string) => (await inbox()).filter((r) => r.customer.phone === phone);
  const issue = async (phone: string) => {
    const [open] = await openFor(phone);
    const response = await call("POST", `/v1/admin/password-resets/${open!.id}/code`, { token: admin.token });
    return { id: open!.id, ...await response.json<{ code: string; customer: { phone: string; locale: string } }>() };
  };

  it("goes from the request to a new password, once", async () => {
    const { token, user } = await register();
    expect((await request(user.phone)).status).toBe(202);
    await request(user.phone);
    expect(await openFor(user.phone)).toHaveLength(1);

    const { id, code, customer } = await issue(user.phone);
    expect(code).toMatch(/^\d{8}$/);
    expect(customer).toMatchObject({ phone: user.phone, locale: "ar" });
    const stored = await env.DB.prepare("SELECT * FROM password_resets WHERE id = ?").bind(id).first();
    expect(JSON.stringify(stored)).not.toContain(code);

    const session = await (await confirm(user.phone, code)).json<Session>();
    expect((await me(session.token)).status).toBe(200);
    expect((await me(token)).status).toBe(401);
    expect((await login(user.phone, PASSWORD)).status).toBe(401);
    expect(await errorOf(await confirm(user.phone, code, "one-more-time"))).toEqual([400, "BAD_CODE"]);

    const { results } = await env.DB.prepare("SELECT action, actor_id FROM audit_log WHERE entity_id = ? ORDER BY id").bind(id).all();
    expect(results).toEqual([
      { action: "password_reset.issued", actor_id: admin.user.id }, { action: "password_reset.used", actor_id: user.id }]);
  });

  it("lets a station-registered customer open their account with a code", async () => {
    const phone = newPhone();
    await env.DB.prepare("INSERT INTO users (id, role, full_name, phone, qr_token) VALUES (?, 'customer', 'Walk In', ?, ?)")
      .bind(crypto.randomUUID(), phone, crypto.randomUUID()).run();
    await request(phone);
    expect((await confirm(phone, (await issue(phone)).code)).status).toBe(200);
  });

  it("accepts a code from only one of several simultaneous requests", async () => {
    const { user } = await register();
    await request(user.phone);
    const { code } = await issue(user.phone);
    const results = await Promise.all([1, 2, 3].map((n) => confirm(user.phone, code, `password-number-${n}`)));
    expect(results.map((r) => r.status).sort()).toEqual([200, 400, 400]);
  });

  it("kills the code after five wrong tries, then allows a new request", async () => {
    const { user } = await register();
    await request(user.phone);
    const { code } = await issue(user.phone);
    const wrong = code === "00000000" ? "11111111" : "00000000";
    for (let i = 0; i < 5; i++) expect((await confirm(user.phone, wrong)).status).toBe(400);
    expect(await errorOf(await confirm(user.phone, code))).toEqual([400, "BAD_CODE"]);
    await request(user.phone);
    expect((await openFor(user.phone)).map((r) => r.status)).toEqual(["requested"]);
    expect((await confirm(user.phone, (await issue(user.phone)).code)).status).toBe(200);
  });

  it("refuses an expired, replaced or dismissed code", async () => {
    const { user } = await register();
    await request(user.phone);
    const first = await issue(user.phone);
    const second = await issue(user.phone);
    if (first.code !== second.code) expect((await confirm(user.phone, first.code)).status).toBe(400);
    await env.DB.prepare("UPDATE password_resets SET code_expires_at = 1 WHERE id = ?").bind(first.id).run();
    expect((await confirm(user.phone, second.code)).status).toBe(400);
    const third = await issue(user.phone);
    const dismiss = () => call("POST", `/v1/admin/password-resets/${first.id}/dismiss`, { token: admin.token });
    expect((await dismiss()).status).toBe(204);
    expect((await dismiss()).status).toBe(404);
    expect((await confirm(user.phone, third.code)).status).toBe(400);
    expect(await openFor(user.phone)).toHaveLength(0);
  });

  it("does not reveal whether a phone has an account, and never covers the manager", async () => {
    const { user } = await register();
    const answers = await Promise.all([user.phone, newPhone(), admin.user.phone].map(async (p) => {
      const r = await request(p);
      return `${r.status} ${await r.text()}`;
    }));
    expect(new Set(answers).size).toBe(1);
    expect(await openFor(admin.user.phone)).toHaveLength(0);
  });

  it("pages through a long inbox without losing or repeating a request", async () => {
    await env.DB.batch(Array.from({ length: 65 }, (_, i) => {
      const id = crypto.randomUUID();
      return [
        env.DB.prepare("INSERT INTO users (id, role, full_name, phone, qr_token) VALUES (?, 'customer', 'Many', ?, ?)")
          .bind(id, `+9647720000${String(i).padStart(3, "0")}`, id),
        env.DB.prepare("INSERT INTO password_resets (id, user_id, requested_at) VALUES (?, ?, 500)").bind(id, id),
      ];
    }).flat());
    const many = (await inbox()).filter((r) => r.customer.phone.startsWith("+9647720000"));
    expect(many).toHaveLength(65);
    expect(new Set(many.map((r) => r.id)).size).toBe(65);
  });
});
