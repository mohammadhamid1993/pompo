import type { Context } from "hono";
import { bodyLimit } from "hono/body-limit";
import type { Env } from "./env";
import { latinDigits, normalizePhone } from "./phone";

export interface SessionUser { id: string; role: "customer" | "admin"; sessionId: string }
export type App = { Bindings: Env; Variables: { user: SessionUser } };

/** An expected refusal. The apps translate [code]; [field] names the input at fault. */
export class ApiError extends Error {
  constructor(
    readonly status: 400 | 401 | 403 | 404 | 409 | 413 | 415 | 429,
    readonly code: string,
    readonly extra: { field?: string; retryAfter?: number } = {},
  ) { super(code); }
}
const invalid = (field: string) => new ApiError(400, "INVALID_INPUT", { field });

export const now = () => Math.floor(Date.now() / 1000);

export const limitBody = (maxSize: number) =>
  bodyLimit({ maxSize, onError: () => { throw new ApiError(413, "TOO_LARGE"); } });

export type Input = Record<string, unknown>;
export async function readInput(c: Context<App>): Promise<Input> {
  let body: unknown;
  try { body = await c.req.json(); } catch { throw invalid("body"); }
  if (typeof body !== "object" || body === null || Array.isArray(body)) throw invalid("body");
  return body as Input;
}

const text = (input: Input, field: string): string => {
  const value = input[field];
  if (typeof value !== "string") throw invalid(field);
  return value;
};
export function readName(input: Input, field = "fullName"): string {
  const name = text(input, field).trim().replace(/\s+/g, " ");
  const length = [...name].length;
  if (length < 2 || length > 80 || /\p{Cc}/u.test(name)) throw invalid(field);
  return name;
}
export function readPhone(input: Input): string {
  const phone = normalizePhone(text(input, "phone"));
  if (!phone) throw invalid("phone");
  return phone;
}
/** A password being set. The upper bound keeps hashing cheap. */
export function readNewPassword(input: Input, field = "password"): string {
  const password = text(input, field);
  if (password.length < 8 || password.length > 128) throw invalid(field);
  return password;
}
/** A password being checked: a wrong length is simply a wrong password. */
export const readPassword = (input: Input, field = "password") => text(input, field).slice(0, 129);
export function readCode(input: Input): string {
  const code = latinDigits(text(input, "code")).replace(/\s/g, "");
  if (!/^\d{8}$/.test(code)) throw invalid("code");
  return code;
}
export type Language = "ar" | "en" | "ckb";
export function readLocale(input: Input): Language {
  const locale = text(input, "locale");
  if (locale !== "ar" && locale !== "en" && locale !== "ckb") throw invalid("locale");
  return locale;
}
