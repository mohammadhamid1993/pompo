import { env } from "cloudflare:workers";
import { beforeAll, beforeEach, describe, expect, it } from "vitest";
import { cleanUp } from "../src/cleanup";
import { changeLane } from "../src/lane";
import type { readOrders } from "../src/sales";
import { adminSession, call, errorOf, newPhone, register, type Session } from "./helpers";

type Order = Awaited<ReturnType<typeof readOrders>>[number];
const db = env.DB;
const key = () => ({ "Idempotency-Key": crypto.randomUUID() });
let admin: Session, customer: Session, car: string, plates = 0;

const post = (path: string, token: string, body: unknown = {}, headers = key()) => call("POST", `/v1${path}`, { token, body, headers });
const read = async <T>(path: string, token?: string) => (await call("GET", `/v1${path}`, { token })).json<T>();
const orderOf = async (response: Response) => {
  if (response.status >= 300) throw new Error(`${response.status} ${await response.text()}`);
  return (await response.json<{ order: Order }>()).order;
};
const vehicle = (plate = `12 A ${++plates}`) => ({ classCode: "sedan", make: "Kia", model: "Rio", year: 2020, color: "white", plate });
const addCar = async (session: Session, plate?: string) =>
  (await (await post("/vehicles", session.token, vehicle(plate))).json<{ id: string }>()).id;
const slots = async (services = "full") =>
  (await read<{ days: { day: string; starts: number[] }[] }>(`/slots?class=sedan&services=${services}`)).days;
const freeStart = async () => (await slots())[2]!.starts[0]!;
const booking = async (more = {}) =>
  ({ vehicleId: car, serviceIds: ["full"], start: await freeStart(), expectedTotal: 25000, ...more });
const book = async (more = {}) => orderOf(await post("/bookings", customer.token, await booking(more)));
const step = (order: Order, name: string) => post(`/admin/orders/${order.id}/wash/${name}`, admin.token);
const pay = (order: Order, tendered = 1_000_000) => post(`/admin/orders/${order.id}/pay`, admin.token, { tendered });
const washed = async (order: Order) => { await orderOf(await step(order, "start")); return orderOf(await step(order, "complete")); };
const loyalty = (session = customer) => read<{ stamps: number; freeWashes: number; history: { kind: string }[] }>("/loyalty", session.token);
const newProduct = async (stock: number, price = 5000) => {
  const { id } = await (await post("/admin/products", admin.token, { name: { ar: "معطر", en: "Freshener", ckb: "بۆنخۆش" },
    description: { ar: "", en: "", ckb: "" }, category: "scent", price, lowStockAt: 1, active: true })).json<{ id: string }>();
  if (stock) await post(`/admin/products/${id}/stock`, admin.token, { delta: stock });
  return id;
};
const stock = (id: string) => db.prepare("SELECT stock FROM products WHERE id = ?").bind(id).first<number>("stock");

beforeAll(async () => {
  admin = await adminSession();
  await db.batch([
    db.prepare("UPDATE working_hours SET is_open = 1, opens_min = 0, closes_min = 1440"),
    db.prepare("INSERT INTO service_prices SELECT id, 'sedan', CASE id WHEN 'full' THEN 25000 WHEN 'exterior' THEN 15000 ELSE 60000 END, 60 FROM services"),
  ]);
});
beforeEach(async () => {
  await db.batch([
    db.prepare("UPDATE wash_jobs SET status = 'completed', completed_at = started_at WHERE status = 'washing'"),
    db.prepare("UPDATE wash_jobs SET status = 'cancelled', cancelled_at = 1, cancelled_by = 'admin' WHERE status = 'waiting'"),
  ]);
  customer = await register();
  car = await addCar(customer);
});

describe("vehicles", () => {
  it("adds, edits and removes a customer's own cars", async () => {
    expect((await call("PUT", `/v1/vehicles/${car}`, { token: customer.token, body: { ...vehicle(), color: "red" } })).status).toBe(204);
    expect((await read<{ vehicles: object[] }>("/vehicles", customer.token)).vehicles).toMatchObject([{ id: car, color: "red" }]);
    const other = await register();
    expect((await call("DELETE", `/v1/vehicles/${car}`, { token: other.token })).status).toBe(404);
    expect((await call("DELETE", `/v1/vehicles/${car}`, { token: customer.token })).status).toBe(204);
    expect((await read<{ vehicles: object[] }>("/vehicles", customer.token)).vehicles).toEqual([]);
  });

  it("never links a plate to a second person by itself, however it is spelled", async () => {
    const other = await register();
    await addCar(customer, "بغداد أ 45678");
    expect(await errorOf(await post("/vehicles", customer.token, vehicle("بغداد-ا ٤٥٦٧٨")))).toEqual([409, "PLATE_YOURS"]);
    for (let i = 0; i < 2; i++) {
      const claim = await post("/vehicles", other.token, vehicle("بغداد ا ٤٥٦٧٨"));
      expect([claim.status, await claim.json()]).toEqual([202, { id: null, claimed: true }]);
    }
    expect(await read("/vehicles", other.token)).toEqual({ vehicles: [], openClaims: ["بغداد ا ٤٥٦٧٨"] });

    const { items } = await read<{ items: { id: string; claimant: { phone: string }; linkedTo: { phone: string } }[] }>("/admin/plate-claims", admin.token);
    expect(items).toHaveLength(1);
    expect(items[0]).toMatchObject({ claimant: { phone: other.user.phone }, linkedTo: { phone: customer.user.phone } });
    expect((await post(`/admin/plate-claims/${items[0]!.id}/approve`, admin.token)).status).toBe(204);
    expect((await read<{ vehicles: object[] }>("/vehicles", other.token)).vehicles).toHaveLength(1);
    expect((await read<{ vehicles: object[] }>("/vehicles", customer.token)).vehicles).toHaveLength(1);
  });

  it("keeps a car that is in the queue", async () => {
    await book();
    expect(await errorOf(await call("DELETE", `/v1/vehicles/${car}`, { token: customer.token }))).toEqual([409, "VEHICLE_BUSY"]);
  });

  it("names the wrong field", async () => {
    for (const [field, value] of Object.entries({ plate: "أ ب", year: 1900, classCode: "tank", make: "" })) {
      const response = await post("/vehicles", customer.token, { ...vehicle(), [field]: value });
      expect(await response.json()).toEqual({ error: { code: "INVALID_INPUT", field } });
    }
  });
});

describe("booking", () => {
  it("takes the slot, shows it to the customer, and frees it on cancelling", async () => {
    const product = await newProduct(3);
    const order = await book({ products: [{ id: product, quantity: 2 }], expectedTotal: 35000 });
    expect(order).toMatchObject({ status: "open", total: 35000, wash: { status: "waiting", source: "booking", vehicle: { make: "Kia" } } });
    expect(order.lines).toMatchObject([{ serviceId: "full" }, { productId: product, quantity: 2 }]);
    expect(await freeStart()).toBeGreaterThan(order.wash!.start);
    expect(await stock(product)).toBe(1);

    const cancel = () => post(`/orders/${order.id}/cancel`, customer.token);
    expect(await orderOf(await cancel())).toMatchObject({ status: "cancelled", wash: { status: "cancelled", cancelledBy: "customer" } });
    await cancel();
    expect(await stock(product)).toBe(3);
    expect(await freeStart()).toBe(order.wash!.start);
  });

  it("gives one time to one of ten customers who ask at once, and nothing to the rest", async () => {
    const start = await freeStart(), product = await newProduct(50);
    const people = await Promise.all(Array.from({ length: 10 }, async () => {
      const session = await register();
      return { session, vehicleId: await addCar(session) };
    }));
    const results = await Promise.all(people.map(({ session, vehicleId }) => post("/bookings", session.token,
      { vehicleId, serviceIds: ["full"], products: [{ id: product, quantity: 1 }], start, expectedTotal: 30000 })));
    expect(results.map((r) => r.status).sort()).toEqual([201, ...Array(9).fill(409)]);
    expect(await stock(product)).toBe(49);
  });

  it("books once when the same request arrives again, or twice at the same moment", async () => {
    const body = await booking(), headers = key();
    const send = async () => orderOf(await post("/bookings", customer.token, body, headers));
    const ids = (await Promise.all([send(), send(), send()])).map((o) => o.id);
    ids.push((await send()).id);
    expect(new Set(ids).size).toBe(1);
    expect(await errorOf(await post("/bookings", customer.token, { ...body, start: body.start + 7200 }, headers))).toEqual([409, "KEY_REUSED"]);
    expect((await call("POST", "/v1/bookings", { token: customer.token, body })).status).toBe(400);
  });

  it("refuses what the customer did not agree to, or cannot have", async () => {
    const attempt = async (more: object) => errorOf(await post("/bookings", customer.token, await booking(more)));
    expect(await attempt({ expectedTotal: 1 })).toEqual([409, "PRICE_CHANGED"]);
    expect(await attempt({ start: 1_000_000_000 })).toEqual([409, "SLOT_TAKEN"]);
    expect(await attempt({ start: await freeStart() + 60 })).toEqual([409, "SLOT_TAKEN"]);
    expect(await attempt({ serviceIds: ["full", "exterior"] })).toEqual([400, "SERVICE_INCLUDED"]);
    expect(await attempt({ serviceIds: ["nothing"] })).toEqual([409, "SERVICE_UNAVAILABLE"]);
    expect(await attempt({ serviceIds: [] })).toEqual([400, "INVALID_INPUT"]);
    expect(await attempt({ freeWash: true, expectedTotal: 0 })).toEqual([409, "NOT_ENOUGH_WASHES"]);
    const other = await register();
    expect(await attempt({ vehicleId: await addCar(other) })).toEqual([400, "INVALID_INPUT"]);
    await db.prepare("UPDATE station SET bookings_paused = 1").run();
    expect(await slots()).toEqual([]);
    const paused = await post("/bookings", customer.token, { vehicleId: car, serviceIds: ["full"], start: 2e9, expectedTotal: 25000 });
    await db.prepare("UPDATE station SET bookings_paused = 0").run();
    expect(await errorOf(paused)).toEqual([409, "BOOKINGS_PAUSED"]);
  });

  it("attaches only the customer's own photos", async () => {
    const jpeg = new Uint8Array([0xff, 0xd8, 0xff, 1]), other = await register();
    const upload = async (token: string) =>
      (await (await call("POST", "/v1/media?purpose=wash_photo", { token, body: jpeg })).json<{ id: string }>()).id;
    const [mine, theirs] = [await upload(customer.token), await upload(other.token)];
    expect(await errorOf(await post("/bookings", customer.token, await booking({ photoIds: [theirs] })))).toEqual([400, "INVALID_INPUT"]);
    expect((await book({ photoIds: [mine] })).wash!.photoIds).toEqual([mine]);
  });

  it("shows an order to its owner only", async () => {
    const order = await book(), other = await register();
    expect((await call("GET", `/v1/orders/${order.id}`, { token: other.token })).status).toBe(404);
    expect((await post(`/orders/${order.id}/cancel`, other.token)).status).toBe(404);
    expect((await read<{ items: Order[] }>("/orders", customer.token)).items.map((o) => o.id)).toEqual([order.id]);
  });
});

describe("at the station", () => {
  const walkIn = async (services = ["full"]) => {
    const { id } = await (await post("/admin/customers", admin.token, { fullName: "Walk In", phone: newPhone() })).json<{ id: string }>();
    const v = await (await post(`/admin/customers/${id}/vehicles`, admin.token, vehicle())).json<{ id: string }>();
    return orderOf(await post("/admin/walk-ins", admin.token, { customerId: id, vehicleId: v.id, serviceIds: services, expectedTotal: 25000 }));
  };
  const lane = async () => (await read<{ items: Order[] }>("/admin/lane", admin.token)).items;

  it("queues walk-ins, washes one car at a time, and moves the rest up", async () => {
    const [a, b] = [await walkIn(), await walkIn()];
    expect((await lane()).map((o) => [o.id, o.wash!.ahead])).toEqual([[a.id, 0], [b.id, 1]]);
    await orderOf(await step(a, "start"));
    expect(await errorOf(await step(b, "start"))).toEqual([409, "LANE_BUSY"]);
    const waiting = (await lane())[1]!.wash!.start;
    await orderOf(await step(a, "complete"));
    const [next] = await lane();
    expect([next!.id, next!.wash!.ahead]).toEqual([b.id, 0]);
    expect(next!.wash!.start).toBeLessThan(waiting);
  });

  it("lets the manager take a car out of order, and undo a start pressed by mistake", async () => {
    const [a, b] = [await walkIn(), await walkIn()];
    await orderOf(await step(b, "start"));
    expect((await lane()).map((o) => o.id)).toEqual([b.id, a.id]);
    expect(await orderOf(await step(b, "undo-start"))).toMatchObject({ wash: { status: "waiting", startedAt: null } });
    expect(await errorOf(await step(b, "complete"))).toEqual([409, "BAD_TRANSITION"]);
    expect(await lane()).toHaveLength(2);
  });

  it("moves a late booking to the end by itself, and drops it after repeated misses", async () => {
    const order = await book();
    const at = order.wash!.start;
    const other = await orderOf(await post("/bookings", customer.token, await booking()));
    const view = async () => (await read<{ order: Order }>(`/orders/${order.id}`, customer.token)).order;
    await changeLane(db, undefined, at + 601);
    let now = await view();
    expect(now.wash).toMatchObject({ lateMoves: 1, promisedStart: at });
    expect(now.wash!.start).toBeGreaterThanOrEqual(other.wash!.end);
    await post(`/orders/${other.id}/cancel`, customer.token);
    await changeLane(db, undefined, now.wash!.start + 601);
    now = await view();
    expect(now.wash!.lateMoves).toBe(2);
    await changeLane(db, undefined, now.wash!.start + 601);
    expect(await view()).toMatchObject({ status: "cancelled", wash: { status: "cancelled", noShow: true } });
  });

  it("finds a customer by phone, plate or QR code", async () => {
    await call("PUT", `/v1/vehicles/${car}`, { token: customer.token, body: vehicle("SUL-99871") });
    for (const q of [customer.user.phone.replace("+964", "0"), "sul 99871", customer.user.qrToken]) {
      const { items } = await read<{ items: { id: string; vehicles: object[] }[] }>(`/admin/customers?q=${encodeURIComponent(q)}`, admin.token);
      expect(items, q).toMatchObject([{ id: customer.user.id, vehicles: [{ id: car }] }]);
    }
    expect(await read("/admin/customers?q=nobody-like-this", admin.token)).toEqual({ items: [], nextCursor: null });
  });

  it("takes the cash once, after the wash, with an invoice and one stamp", async () => {
    const order = await book();
    expect(await errorOf(await pay(order))).toEqual([409, "WASH_NOT_COMPLETED"]);
    await washed(order);
    expect(await errorOf(await pay(order, 24999))).toEqual([400, "INVALID_INPUT"]);
    const results = await Promise.all([pay(order), pay(order), pay(order)]);
    expect(results.map((r) => r.status).sort()).toEqual([200, 409, 409]);
    const paid = (await read<{ order: Order }>(`/orders/${order.id}`, customer.token)).order;
    expect(paid).toMatchObject({ status: "paid", invoice: { total: 25000, customer: { fullName: "Sara Ali" }, vehicle: { make: "Kia" } } });
    expect(await loyalty()).toMatchObject({ stamps: 1, freeWashes: 0 });
    expect(await errorOf(await post(`/orders/${order.id}/cancel`, customer.token))).toEqual([409, "TOO_LATE_TO_CANCEL"]);
  });

  it("does not stamp polishing", async () => {
    const order = await book({ serviceIds: ["body_polish"], expectedTotal: 60000 });
    await washed(order);
    await orderOf(await pay(order));
    expect((await loyalty()).stamps).toBe(0);
  });

  it("gives the tenth wash free, returns it if cancelled, and charges for the rest of the order", async () => {
    await db.prepare("INSERT INTO loyalty_entries (id, user_id, kind, delta, reason, created_by) VALUES (?, ?, 'correction', 9, 'test', ?)")
      .bind(crypto.randomUUID(), customer.user.id, admin.user.id).run();
    const free = { serviceIds: ["exterior", "body_polish"], freeWash: true, expectedTotal: 60000 };
    const first = await book(free);
    expect(first).toMatchObject({ subtotal: 75000, freeWashValue: 15000 });
    expect(await loyalty()).toMatchObject({ stamps: 0, freeWashes: 0 });
    expect(await errorOf(await post("/bookings", customer.token, await booking(free)))).toEqual([409, "NOT_ENOUGH_WASHES"]);
    await Promise.all([1, 2].map(() => post(`/orders/${first.id}/cancel`, customer.token)));
    expect(await loyalty()).toMatchObject({ stamps: 9, freeWashes: 1 });

    const second = await book(free);
    await washed(second);
    await orderOf(await pay(second, 60000));
    expect(await loyalty()).toMatchObject({ stamps: 0 });
  });

  it("takes one review, of a finished wash", async () => {
    const order = await book(), review = () => post(`/orders/${order.id}/review`, customer.token, { stars: 5, comment: "نظيفة" });
    expect(await errorOf(await review())).toEqual([409, "WASH_NOT_COMPLETED"]);
    await washed(order);
    expect((await orderOf(await review())).wash!.review).toEqual({ stars: 5, comment: "نظيفة" });
    expect(await errorOf(await review())).toEqual([409, "ALREADY_REVIEWED"]);
  });
});

describe("shop", () => {
  const order = (products: object[], expectedTotal: number) => post("/orders", customer.token, { products, expectedTotal });

  it("sells the last piece once, whoever asks", async () => {
    const product = await newProduct(1);
    const people = await Promise.all(Array.from({ length: 6 }, () => register()));
    const results = await Promise.all(people.map((p) => post("/orders", p.token, { products: [{ id: product, quantity: 1 }], expectedTotal: 5000 })));
    expect(results.map((r) => r.status).sort()).toEqual([201, 409, 409, 409, 409, 409]);
    expect(await stock(product)).toBe(0);
  });

  it("holds an order for three days, then puts it back", async () => {
    const product = await newProduct(5);
    const held = await orderOf(await order([{ id: product, quantity: 2 }], 10000));
    await cleanUp(env);
    expect(await stock(product)).toBe(3);
    await db.prepare("UPDATE orders SET created_at = 1 WHERE id = ?").bind(held.id).run();
    await cleanUp(env);
    expect(await stock(product)).toBe(5);
    expect(await errorOf(await pay(held))).toEqual([409, "BAD_TRANSITION"]);
  });

  it("is paid for at the counter without a wash", async () => {
    const product = await newProduct(5), sold = await orderOf(await order([{ id: product, quantity: 1 }], 5000));
    expect(await orderOf(await pay(sold))).toMatchObject({ status: "paid", wash: null, invoice: { vehicle: null } });
    expect((await loyalty()).stamps).toBe(0);
  });

  it("refuses bad baskets", async () => {
    const product = await newProduct(5);
    expect(await errorOf(await order([], 0))).toEqual([400, "INVALID_INPUT"]);
    expect(await errorOf(await order([{ id: product, quantity: 0 }], 0))).toEqual([400, "INVALID_INPUT"]);
    expect(await errorOf(await order([{ id: product, quantity: 1 }, { id: product, quantity: 1 }], 10000))).toEqual([400, "INVALID_INPUT"]);
    expect(await errorOf(await order([{ id: product, quantity: 6 }], 30000))).toEqual([409, "OUT_OF_STOCK"]);
  });

  it("lists active products with their real stock, and corrects stock only with a reason", async () => {
    const product = await newProduct(5);
    const listed = async () => (await read<{ products: { id: string; stock: number }[] }>("/products")).products.find((p) => p.id === product);
    expect(await listed()).toMatchObject({ stock: 5, price: 5000 });
    expect((await post(`/admin/products/${product}/stock`, admin.token, { delta: -1 })).status).toBe(400);
    expect(await (await post(`/admin/products/${product}/stock`, admin.token, { delta: -1, reason: "broken" })).json()).toEqual({ stock: 4 });
    expect(await errorOf(await post(`/admin/products/${product}/stock`, admin.token, { delta: -9, reason: "broken" }))).toEqual([409, "OUT_OF_STOCK"]);
    await call("PUT", `/v1/admin/products/${product}`, { token: admin.token, body: { name: { ar: "x", en: "x", ckb: "x" },
      description: { ar: "", en: "", ckb: "" }, category: "scent", price: 1, lowStockAt: 1, active: false } });
    expect(await listed()).toBeUndefined();
  });
});
