import { randomBytes, scrypt, timingSafeEqual } from "node:crypto";

// OWASP's scrypt setting for 16 MB of memory. A Worker isolate has 128 MB in all.
const [N, R, P, KEY_BYTES] = [2 ** 14, 8, 5, 32];

const derive = (password: string, salt: Uint8Array, n: number, r: number, p: number): Promise<Uint8Array> =>
  new Promise((resolve, reject) =>
    scrypt(password.normalize("NFKC"), salt, KEY_BYTES, { N: n, r, p, maxmem: 64 * 1024 * 1024 },
      (error, key) => error ? reject(error) : resolve(key)));

/** scrypt$N$r$p$salt$key. The settings travel with the hash, so they can be raised later. */
export async function hashPassword(password: string): Promise<string> {
  const salt = randomBytes(16);
  const key = await derive(password, salt, N, R, P);
  return ["scrypt", N, R, P, salt.toString("base64"), Buffer.from(key).toString("base64")].join("$");
}

const NOBODY = `scrypt$${N}$${R}$${P}$AAAAAAAAAAAAAAAAAAAAAA==$${"A".repeat(43)}=`;

/** Without a stored hash it does the same work and says no, so timing does not reveal who has an account. */
export async function verifyPassword(password: string, stored: string | null): Promise<boolean> {
  const [, n, r, p, salt, key] = (stored ?? NOBODY).split("$");
  const actual = await derive(password, Buffer.from(salt!, "base64"), Number(n), Number(r), Number(p));
  return timingSafeEqual(actual, Buffer.from(key!, "base64")) && stored !== null;
}
