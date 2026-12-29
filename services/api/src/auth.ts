import { Hono, type Context, type MiddlewareHandler } from "hono";
import {
  ApiError, limitBody, now, readCode, readInput, readLocale, readName, readNewPassword, readPassword, readPhone,
  type App, type SessionUser,
} from "./http";
import { address, forgetGuesses, sha256, takeAttempt, takeGuess } from "./limits";
import { hashPassword, verifyPassword } from "./password";

const DAY = 86400;
/** A customer who keeps using the app stays signed in. The manager signs in again every week. */
const lifetime = { customer: 180 * DAY, admin: 7 * DAY };

type Role = SessionUser["role"];
interface UserRow { id: string; role: Role; full_name: string; phone: string; locale: string; qr_token: string }
const PROFILE = "id, role, full_name, phone, locale, qr_token";
const profile = (u: UserRow) =>
  ({ id: u.id, role: u.role, fullName: u.full_name, phone: u.phone, locale: u.locale, qrToken: u.qr_token });

const randomToken = () => btoa(String.fromCharCode(...crypto.getRandomValues(new Uint8Array(32))))
  .replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");

/** The token leaves here once; the database keeps only its hash. */
async function openSession(db: D1Database, user: UserRow) {
  const token = randomToken();
  await db.prepare("INSERT INTO sessions (id, user_id, token_hash, expires_at) VALUES (?, ?, ?, ?)")
    .bind(crypto.randomUUID(), user.id, await sha256(token), now() + lifetime[user.role]).run();
  return { token, user: profile(user) };
}

export async function findSession(c: Context<App>): Promise<SessionUser | null> {
  const token = /^Bearer ([\w-]{43})$/.exec(c.req.header("Authorization") ?? "")?.[1];
  if (!token) return null;
  const db = c.env.DB, at = now();
  const row = await db.prepare(`SELECT s.id AS session_id, s.expires_at, u.id, u.role FROM sessions s
      JOIN users u ON u.id = s.user_id
      WHERE s.token_hash = ? AND s.revoked_at IS NULL AND s.expires_at > ? AND u.is_active = 1`)
    .bind(await sha256(token), at).first<{ session_id: string; expires_at: number; id: string; role: Role }>();
  if (!row) return null;
  if (row.role === "customer" && row.expires_at - at < lifetime.customer / 2) {
    await db.prepare("UPDATE sessions SET expires_at = ? WHERE id = ?")
      .bind(at + lifetime.customer, row.session_id).run();
  }
  return { id: row.id, role: row.role, sessionId: row.session_id };
}

/** Any signed-in person, or only the given role. The role is read from the database on every request. */
export const requireUser = (role?: Role): MiddlewareHandler<App> => async (c, next) => {
  const user = await findSession(c);
  if (!user) throw new ApiError(401, "UNAUTHENTICATED");
  if (role && user.role !== role) throw new ApiError(403, "FORBIDDEN");
  c.set("user", user);
  await next();
};

export const auth = new Hono<App>();
auth.use(limitBody(16 * 1024));
auth.use(async (c, next) => { await next(); c.header("Cache-Control", "no-store"); });

auth.post("/register", async (c) => {
  const input = await readInput(c);
  const [name, phone, password, locale] = [readName(input), readPhone(input), readNewPassword(input), readLocale(input)];
  await takeAttempt(c.env.DB, [{ key: `register:${address(c)}`, max: 30, seconds: 3600 }]);
  // A customer the manager registered at the station also gets PHONE_TAKEN: opening that account, with its
  // wash history and free washes, goes through a code the manager sends to the phone itself.
  const user = await c.env.DB.prepare(`INSERT INTO users (id, role, full_name, phone, password_hash, locale, qr_token)
      VALUES (?, 'customer', ?, ?, ?, ?, ?) ON CONFLICT(phone) DO NOTHING RETURNING ${PROFILE}`)
    .bind(crypto.randomUUID(), name, phone, await hashPassword(password), locale, randomToken()).first<UserRow>();
  if (!user) throw new ApiError(409, "PHONE_TAKEN");
  return c.json(await openSession(c.env.DB, user), 201);
});

const login = (role: Role) => async (c: Context<App>) => {
  const input = await readInput(c);
  const [phone, password] = [readPhone(input), readPassword(input)];
  await takeGuess(c, phone);
  const user = await c.env.DB.prepare(
    `SELECT ${PROFILE}, password_hash FROM users WHERE phone = ? AND role = ? AND is_active = 1`)
    .bind(phone, role).first<UserRow & { password_hash: string | null }>();
  // One answer for an unknown phone, a wrong password and the wrong app.
  if (!await verifyPassword(password, user?.password_hash ?? null)) throw new ApiError(401, "BAD_CREDENTIALS");
  await forgetGuesses(c, phone);
  return c.json(await openSession(c.env.DB, user!));
};
auth.post("/login", login("customer"));
auth.post("/admin-login", login("admin"));

auth.post("/logout", requireUser(), async (c) => {
  await c.env.DB.prepare("UPDATE sessions SET revoked_at = ? WHERE id = ?").bind(now(), c.get("user").sessionId).run();
  return c.body(null, 204);
});

/** Always the same answer, so nobody learns from it which phones have accounts. */
auth.post("/password-reset", async (c) => {
  const phone = readPhone(await readInput(c));
  await takeAttempt(c.env.DB, [
    { key: `reset:${address(c)}:${phone}`, max: 5, seconds: 3600 },
    { key: `reset:${address(c)}`, max: 30, seconds: 3600 },
  ]);
  const at = now();
  await c.env.DB.batch([
    // A code that can no longer be used goes back to the manager as a new request.
    c.env.DB.prepare(`UPDATE password_resets SET status = 'requested', code_hash = NULL, code_expires_at = NULL,
        attempts = 0, issued_at = NULL, requested_at = ?1
      WHERE status = 'issued' AND (code_expires_at <= ?1 OR attempts >= 5)
        AND user_id = (SELECT id FROM users WHERE phone = ?2)`).bind(at, phone),
    c.env.DB.prepare(`INSERT INTO password_resets (id, user_id, requested_at)
      SELECT ?, id, ? FROM users WHERE phone = ? AND role = 'customer' AND is_active = 1
      ON CONFLICT DO NOTHING`).bind(crypto.randomUUID(), at, phone),
  ]);
  return c.json({ status: "received" }, 202);
});

auth.post("/password-reset/confirm", async (c) => {
  const input = await readInput(c);
  const [phone, code, password] = [readPhone(input), readCode(input), readNewPassword(input)];
  await takeGuess(c, phone);
  const db = c.env.DB, at = now();
  // The attempt is counted before the code is checked, so parallel guesses cannot exceed five.
  const reset = await db.prepare(`UPDATE password_resets SET attempts = attempts + 1
      WHERE status = 'issued' AND code_expires_at > ? AND attempts < 5
        AND user_id = (SELECT id FROM users WHERE phone = ? AND role = 'customer' AND is_active = 1)
      RETURNING id, user_id, code_hash`).bind(at, phone)
    .first<{ id: string; user_id: string; code_hash: string }>();
  if (!await verifyPassword(code, reset?.code_hash ?? null) || !reset) throw new ApiError(400, "BAD_CODE");

  const usable = "EXISTS (SELECT 1 FROM password_resets WHERE id = ? AND status = 'issued' AND code_hash = ?)";
  const results = await db.batch([
    db.prepare(`UPDATE users SET password_hash = ?, updated_at = ? WHERE id = ? AND ${usable}`)
      .bind(await hashPassword(password), at, reset.user_id, reset.id, reset.code_hash),
    db.prepare(`UPDATE sessions SET revoked_at = ? WHERE user_id = ? AND revoked_at IS NULL AND ${usable}`)
      .bind(at, reset.user_id, reset.id, reset.code_hash),
    db.prepare(`INSERT INTO audit_log (actor_id, action, entity, entity_id)
      SELECT ?, 'password_reset.used', 'password_reset', ? WHERE ${usable}`)
      .bind(reset.user_id, reset.id, reset.id, reset.code_hash),
    // Last: this is what makes the code unusable for a second request.
    db.prepare("UPDATE password_resets SET status = 'used', used_at = ? WHERE id = ? AND status = 'issued' AND code_hash = ?")
      .bind(at, reset.id, reset.code_hash),
  ]);
  if (results.at(-1)!.meta.changes !== 1) throw new ApiError(400, "BAD_CODE");
  await forgetGuesses(c, phone);
  const user = await db.prepare(`SELECT ${PROFILE} FROM users WHERE id = ?`).bind(reset.user_id).first<UserRow>();
  return c.json(await openSession(db, user!));
});

export const me = new Hono<App>();
me.use(limitBody(16 * 1024), requireUser());
me.use(async (c, next) => { await next(); c.header("Cache-Control", "no-store"); });

me.get("/", async (c) => {
  const user = await c.env.DB.prepare(`SELECT ${PROFILE} FROM users WHERE id = ?`).bind(c.get("user").id).first<UserRow>();
  return c.json({ user: profile(user!) });
});

/** The phone is not here: it is the identity the manager's codes go to, so only the manager changes it. */
me.patch("/", async (c) => {
  const input = await readInput(c);
  const user = await c.env.DB.prepare(`UPDATE users SET full_name = coalesce(?, full_name), locale = coalesce(?, locale),
      updated_at = ? WHERE id = ? RETURNING ${PROFILE}`)
    .bind(input.fullName === undefined ? null : readName(input), input.locale === undefined ? null : readLocale(input),
      now(), c.get("user").id).first<UserRow>();
  return c.json({ user: profile(user!) });
});

me.post("/password", async (c) => {
  const input = await readInput(c);
  const [current, password] = [readPassword(input, "currentPassword"), readNewPassword(input)];
  const db = c.env.DB, { id, sessionId } = c.get("user");
  await takeAttempt(db, [{ key: `password:${id}`, max: 8, seconds: 900 }]);
  const row = await db.prepare("SELECT password_hash FROM users WHERE id = ?").bind(id).first<{ password_hash: string | null }>();
  if (!await verifyPassword(current, row!.password_hash)) throw new ApiError(400, "WRONG_PASSWORD");
  await db.batch([
    db.prepare("UPDATE users SET password_hash = ?, updated_at = ? WHERE id = ?").bind(await hashPassword(password), now(), id),
    db.prepare("UPDATE sessions SET revoked_at = ? WHERE user_id = ? AND id <> ? AND revoked_at IS NULL").bind(now(), id, sessionId),
    db.prepare("INSERT INTO audit_log (actor_id, action, entity, entity_id) VALUES (?1, 'password.changed', 'user', ?1)").bind(id),
  ]);
  return c.body(null, 204);
});
