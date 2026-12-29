// Creates the manager's account, or gives it a new phone and password if it exists.
//   npm run admin:local     the developer's database
//   npm run admin:remote    the real one (needs Cloudflare access, which is what protects it)
// There is deliberately no API for this. The password is typed here and only its hash is sent.
import { spawnSync } from "node:child_process";
import { randomBytes, randomUUID } from "node:crypto";
import { createInterface } from "node:readline/promises";
import { Writable } from "node:stream";
import { hashPassword } from "../src/password.ts";
import { normalizePhone } from "../src/phone.ts";

const target = process.argv[2];
if (target !== "--local" && target !== "--remote") throw new Error("Use --local or --remote");
function stop(message: string): never {
  console.error(message);
  process.exit(1);
  throw new Error(message);
}

let hidden = false;
const screen = new Writable({
  write(chunk, _encoding, done) { if (!hidden) process.stdout.write(chunk); done(); },
});
const prompt = createInterface({ input: process.stdin, output: screen, terminal: process.stdin.isTTY });
const lines = prompt[Symbol.asyncIterator]();
const ask = async (question: string, secret = false) => {
  process.stdout.write(question);
  hidden = secret;
  const { value } = await lines.next();
  hidden = false;
  if (secret) process.stdout.write("\n");
  return String(value ?? "");
};

const name = (await ask("Manager's full name: ")).trim();
if (name.length < 2 || name.length > 80) stop("The name must be 2 to 80 characters.");
const phone = normalizePhone(await ask("Phone (07XXXXXXXXX): ")) ?? stop("Not an Iraqi mobile number.");
const password = await ask("Password (12 characters or more): ", true);
if (password.length < 12 || password.length > 128) stop("The password must be 12 to 128 characters.");
if (await ask("Password again: ", true) !== password) stop("The two passwords differ.");
prompt.close();

const quote = (text: string) => `'${text.replaceAll("'", "''")}'`;
const [hash, id, qr] = [await hashPassword(password), randomUUID(), randomBytes(32).toString("base64url")];
const sql = `
UPDATE users SET full_name = ${quote(name)}, phone = ${quote(phone)}, password_hash = ${quote(hash)}, is_active = 1, updated_at = unixepoch() WHERE role = 'admin';
INSERT INTO users (id, role, full_name, phone, password_hash, qr_token) SELECT '${id}', 'admin', ${quote(name)}, ${quote(phone)}, ${quote(hash)}, '${qr}' WHERE NOT EXISTS (SELECT 1 FROM users WHERE role = 'admin');
UPDATE sessions SET revoked_at = unixepoch() WHERE revoked_at IS NULL AND user_id = (SELECT id FROM users WHERE role = 'admin');
INSERT INTO audit_log (actor_id, action, entity, entity_id) SELECT id, 'admin.credentials_set', 'user', id FROM users WHERE role = 'admin';`;

const run = spawnSync("npx", ["wrangler", "d1", "execute", "DB", target, "--yes", "--command", sql], { encoding: "utf8" });
if (run.status !== 0) {
  const output = run.stdout + run.stderr;
  if (output.includes("users.phone")) stop("That phone already belongs to a customer account. Use another number.");
  if (output.includes("no such table")) stop("The database has no tables yet. Apply the migrations first.");
  stop(output.replaceAll(hash, "[hash]"));
}
console.log("The manager can sign in now. Any earlier manager session has ended.");
