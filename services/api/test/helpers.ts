import { env } from "cloudflare:workers";
import { app } from "../src/index";
import { hashPassword } from "../src/password";

let sequence = 0;
export const newPhone = () => `+964771${String(++sequence).padStart(7, "0")}`;
/** Each call comes from its own address unless one is given, so limits do not leak between tests. */
export function call(method: string, path: string, { body, token, ip = `10.0.${sequence >> 8}.${++sequence & 255}`, headers = {} }:
  { body?: unknown; token?: string; ip?: string; headers?: Record<string, string> } = {}) {
  const raw = body instanceof Uint8Array || typeof body === "string";
  return app.request(path, {
    method,
    headers: { "CF-Connecting-IP": ip, ...(token && { Authorization: `Bearer ${token}` }), ...headers },
    ...(body !== undefined && { body: raw ? body as BodyInit : JSON.stringify(body) }),
  }, env);
}
export const errorOf = async (response: Response) =>
  [response.status, (await response.json<{ error: { code: string } }>()).error.code];

export interface Session { token: string; user: { id: string; role: string; fullName: string; phone: string; locale: string; qrToken: string } }
export const PASSWORD = "bubbles-and-foam";
export async function register(phone = newPhone()): Promise<Session> {
  const response = await call("POST", "/v1/auth/register", { body: { fullName: "Sara Ali", phone, password: PASSWORD, locale: "ar" } });
  if (response.status !== 201) throw new Error(await response.text());
  return response.json<Session>();
}
export async function adminSession(): Promise<Session> {
  const phone = "+9647900000000";
  await env.DB.prepare(`INSERT INTO users (id, role, full_name, phone, password_hash, qr_token)
    VALUES (?, 'admin', 'Manager', ?, ?, ?) ON CONFLICT DO NOTHING`)
    .bind(crypto.randomUUID(), phone, await hashPassword(PASSWORD), crypto.randomUUID()).run();
  return (await call("POST", "/v1/auth/admin-login", { body: { phone, password: PASSWORD } })).json<Session>();
}
