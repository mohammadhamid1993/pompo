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

/** One line of text, trimmed. */
export function readText(input: Input, field: string, min: number, max: number): string {
  const value = text(input, field).trim().replace(/\s+/g, " "), length = [...value].length;
  if (length < min || length > max || /\p{Cc}/u.test(value)) throw invalid(field);
  return value;
}
export function readInt(input: Input, field: string, min: number, max: number): number {
  const value = input[field];
  if (typeof value !== "number" || !Number.isInteger(value) || value < min || value > max) throw invalid(field);
  return value;
}
export function readFlag(input: Input, field: string): boolean {
  const value = input[field] ?? false;
  if (typeof value !== "boolean") throw invalid(field);
  return value;
}
/** Null when it is missing. Otherwise it has to be right. */
export const readOptional = <T>(input: Input, field: string, read: (input: Input, field: string) => T): T | null =>
  input[field] == null ? null : read(input, field);
export function readList<T>(input: Input, field: string, max: number, read: (item: Input) => T): T[] {
  const value = input[field] ?? [];
  if (!Array.isArray(value) || value.length > max) throw invalid(field);
  return value.map((item: unknown) => {
    if (typeof item !== "object" || item === null) throw invalid(field);
    try { return read(item as Input); } catch { throw invalid(field); }
  });
}
export const DAY_PATTERN = /^\d{4}-\d\d-\d\d$/;
export function readIds(input: Input, field: string, max: number): string[] {
  const value = input[field] ?? [];
  if (!Array.isArray(value) || value.length > max || value.some((v) => typeof v !== "string" || !v || v.length > 64)
    || new Set(value).size !== value.length) throw invalid(field);
  return value as string[];
}
export function readProducts(input: Input): { id: string; quantity: number }[] {
  const value = input.products ?? [];
  if (!Array.isArray(value) || value.length > 30) throw invalid("products");
  const list = value.map((v: unknown) => {
    if (typeof v !== "object" || v === null) throw invalid("products");
    return { id: readText(v as Input, "id", 1, 64), quantity: readInt(v as Input, "quantity", 1, 99) };
  });
  if (new Set(list.map((p) => p.id)).size !== list.length) throw invalid("products");
  return list;
}
export function readText3(input: Input, field: string, min: number, max: number): [string, string, string] {
  const value = input[field];
  if (typeof value !== "object" || value === null) throw invalid(field);
  try {
    return [readText(value as Input, "ar", min, max), readText(value as Input, "en", min, max), readText(value as Input, "ckb", min, max)];
  } catch { throw invalid(field); }
}

/** Newest first, by time then id. The cursor is the last row already shown. */
export const PAGE = 20;
export const readCursor = (c: Context<App>): [number, string] => {
  const [, at, id] = /^(\d{1,12})_([\w-]{1,64})$/.exec(c.req.query("cursor") ?? "") ?? [];
  return at ? [Number(at), id!] : [Number.MAX_SAFE_INTEGER, ""];
};
