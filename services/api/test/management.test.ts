import { env } from "cloudflare:workers";
import { beforeAll, beforeEach, describe, expect, it } from "vitest";
import { dayOf, dayStart, firstFit, isoDay, weekdayOf, type Station } from "../src/calendar";
import { sendCampaigns } from "../src/campaigns";
import type { readOrders } from "../src/sales";
import { adminSession, call, errorOf, newPhone, register, type Session } from "./helpers";

type Order = Awaited<ReturnType<typeof readOrders>>[number];
const db = env.DB;
const key = () => ({ "Idempotency-Key": crypto.randomUUID() });
let admin: Session, customer: Session, car: string, plates = 0;

const post = (path: string, token: string, body: unknown = {}, headers = key()) => call("POST", `/v1${path}`, { token, body, headers });
const put = (path: string, body: unknown) => call("PUT", `/v1/admin${path}`, { token: admin.token, body });
const read = async <T>(path: string, token = admin.token) => (await call("GET", `/v1${path}`, { token })).json<T>();
const made = async <T>(response: Response) => {
  if (response.status >= 300) throw new Error(`${response.status} ${await response.text()}`);
  return response.json<T>();
};
const orderOf = async (response: Response) => (await made<{ order: Order }>(response)).order;
const fieldOf = async (response: Response) => (await response.json<{ error: { field?: string } }>()).error.field;
const text3 = (en: string) => ({ ar: en, en, ckb: en });
const vehicle = () => ({ classCode: "sedan", make: "Kia", model: "Rio", year: 2020, color: "white", plate: `55 M ${++plates}` });
const today = () => isoDay(dayOf(Date.now() / 1000));

const offer = (more = {}) => ({ code: null, name: text3("Offer"), kind: "percent", value: 10, minTotal: 0, appliesTo: "all", active: true, ...more });
const addOffer = async (more = {}) => (await made<{ id: string }>(await post("/admin/promotions", admin.token, offer(more)))).id;
const quote = (more = {}, session = customer) => post("/quote", session.token, { classCode: "sedan", serviceIds: ["full"], ...more });
const priced = async (more = {}) => made<{ total: number; discount: number; promotion: { code: string | null } | null }>(await quote(more));
const product = async (stock: number, price = 5000) => {
  const { id } = await made<{ id: string }>(await post("/admin/products", admin.token,
    { name: text3("Wax"), description: text3(""), category: "care", price, lowStockAt: 1, active: true }));
  await made(await post(`/admin/products/${id}/stock`, admin.token, { delta: stock }));
  return id;
};
const start = async () => (await read<{ days: { starts: number[] }[] }>("/slots?class=sedan&services=full")).days[2]!.starts[0]!;
const book = async (more: object, session = customer) =>
  post("/bookings", session.token, { vehicleId: car, serviceIds: ["full"], start: await start(), ...more });
const wash = async (order: Order) => {
  for (const step of ["start", "complete"]) await made(await post(`/admin/orders/${order.id}/wash/${step}`, admin.token));
};

beforeAll(async () => {
  admin = await adminSession();
  await db.batch([
    db.prepare("UPDATE working_hours SET is_open = 1, opens_min = 0, closes_min = 1440"),
    db.prepare("INSERT INTO service_prices SELECT id, 'sedan', CASE id WHEN 'full' THEN 25000 WHEN 'exterior' THEN 15000 ELSE 60000 END, 60 FROM services"),
  ]);
});
beforeEach(async () => {
  await db.batch([
    db.prepare("UPDATE promotions SET is_active = 0"),
    db.prepare("UPDATE wash_jobs SET status = 'completed', completed_at = started_at WHERE status = 'washing'"),
    db.prepare("UPDATE wash_jobs SET status = 'cancelled', cancelled_at = 1, cancelled_by = 'admin' WHERE status = 'waiting'"),
  ]);
  customer = await register();
  car = (await made<{ id: string }>(await post("/vehicles", customer.token, vehicle()))).id;
});

describe("offers and coupons", () => {
  it("applies the best offer by itself, in amounts that can be paid in cash", async () => {
    expect(await priced()).toMatchObject({ total: 25000, discount: 0, promotion: null });
    await addOffer({ value: 7 });
    expect(await priced()).toMatchObject({ total: 23250, discount: 1750 });
    await addOffer({ kind: "amount", value: 4000 });
    expect(await priced()).toMatchObject({ total: 21000 });
    await addOffer({ kind: "amount", value: 90000 });
    expect(await priced()).toMatchObject({ total: 0 });
    expect((await read<{ offers: object[] }>("/catalog")).offers).toHaveLength(3);
  });

  it("discounts only what it covers, and never the free wash", async () => {
    const wax = await product(5), basket = { products: [{ id: wax, quantity: 2 }] };
    const id = await addOffer({ appliesTo: "products", value: 50 });
    expect(await priced(basket)).toMatchObject({ total: 30000 });
    await put(`/promotions/${id}`, offer({ appliesTo: "selected", targets: ["full"], value: 50 }));
    expect(await priced(basket)).toMatchObject({ total: 22500 });
    await db.prepare("INSERT INTO loyalty_entries (id, user_id, kind, delta, reason, created_by) VALUES (?, ?, 'correction', 9, 'x', ?)")
      .bind(crypto.randomUUID(), customer.user.id, admin.user.id).run();
    expect(await priced({ ...basket, freeWash: true })).toMatchObject({ total: 10000, discount: 0 });
  });

  it("counts a weekday by the day of the wash, not the day of booking", async () => {
    const tomorrow = dayStart(dayOf(Date.now() / 1000) + 1) + 3600;
    await addOffer({ weekday: weekdayOf(dayOf(tomorrow)) });
    expect(await priced()).toMatchObject({ discount: 0 });
    expect(await priced({ start: tomorrow })).toMatchObject({ discount: 2500 });
  });

  it("says why a coupon is refused", async () => {
    await addOffer({ code: "min", kind: "amount", value: 1000, minTotal: 25001 });
    await addOffer({ code: "WAX", appliesTo: "products" });
    await addOffer({ code: "OLD", endsAt: 1000 });
    await addOffer({ code: "SOON", startsAt: 9_000_000_000 });
    const why = async (coupon: string) => errorOf(await quote({ coupon }));
    expect(await why("nothing")).toEqual([409, "COUPON_INVALID"]);
    expect(await why("OLD")).toEqual([409, "COUPON_INVALID"]);
    expect(await why("SOON")).toEqual([409, "COUPON_INVALID"]);
    expect(await why("MIN")).toEqual([409, "COUPON_MINIMUM"]);
    expect(await why("wax")).toEqual([409, "COUPON_NOT_FOR_THIS"]);
    expect(await fieldOf(await quote({ coupon: "nothing" }))).toBe("coupon");
  });

  it("uses a coupon once per customer, and gives the use back on cancelling", async () => {
    await addOffer({ code: "HELLO٥", value: 20, maxUsesPerUser: 1 });
    const first = await orderOf(await book({ coupon: " hello5 ", expectedTotal: 20000 }));
    expect(first).toMatchObject({ discount: 5000, total: 20000, promotion: { code: "HELLO5" } });
    expect(await errorOf(await quote({ coupon: "HELLO5" }))).toEqual([409, "COUPON_USED"]);
    await made(await post(`/orders/${first.id}/cancel`, customer.token));
    expect(await priced({ coupon: "HELLO5" })).toMatchObject({ total: 20000 });
  });

  it("gives the last use of a coupon to one of six who ask at once", async () => {
    await addOffer({ code: "ONE", kind: "amount", value: 1000, maxUses: 1 });
    const wax = await product(20), people = await Promise.all(Array.from({ length: 6 }, () => register()));
    const results = await Promise.all(people.map((p) => post("/orders", p.token,
      { products: [{ id: wax, quantity: 1 }], coupon: "ONE", expectedTotal: 4000 })));
    expect(results.map((r) => r.status).sort()).toEqual([201, 409, 409, 409, 409, 409]);
    expect(await db.prepare("SELECT stock FROM products WHERE id = ?").bind(wax).first("stock")).toBe(19);
  });

  it("limits how often codes can be tried", async () => {
    for (let i = 0; i < 60; i++) await quote({ coupon: `TRY${i}` });
    expect(await errorOf(await quote({ coupon: "TRY" }))).toEqual([429, "RATE_LIMITED"]);
    expect((await quote()).status).toBe(200);
  });

  it("refuses an offer that makes no sense, or a code in use", async () => {
    await addOffer({ code: "TAKEN" });
    const wrong = async (more: object) => fieldOf(await post("/admin/promotions", admin.token, offer(more)));
    expect(await wrong({ value: 101 })).toBe("value");
    expect(await wrong({ startsAt: 5, endsAt: 5 })).toBe("endsAt");
    expect(await wrong({ appliesTo: "selected" })).toBe("targets");
    expect(await wrong({ appliesTo: "selected", targets: ["nothing"] })).toBe("targets");
    expect(await wrong({ code: "a b" })).toBe("code");
    expect(await errorOf(await post("/admin/promotions", admin.token, offer({ code: "taken" })))).toEqual([409, "CODE_TAKEN"]);
    expect((await put("/promotions/nothing", offer())).status).toBe(404);
  });
});

describe("the counter", () => {
  it("books for a customer, also while bookings are paused", async () => {
    await db.prepare("UPDATE station SET bookings_paused = 1").run();
    const { days } = await read<{ days: { starts: number[] }[] }>("/admin/slots?class=sedan&services=full");
    const order = await orderOf(await post("/admin/bookings", admin.token,
      { customerId: customer.user.id, vehicleId: car, serviceIds: ["full"], start: days[1]!.starts[0], expectedTotal: 25000 }));
    await db.prepare("UPDATE station SET bookings_paused = 0").run();
    expect(order).toMatchObject({ customer: { id: customer.user.id }, wash: { source: "booking" } });
    expect((await read<{ items: Order[] }>("/orders", customer.token)).items).toHaveLength(1);
  });

  it("sells products to anyone, once, even when the request is sent again", async () => {
    const wax = await product(5), headers = key();
    const sale = { products: [{ id: wax, quantity: 2 }], expectedTotal: 10000, tendered: 25000 };
    const [a, b] = await Promise.all([1, 2].map(() => post("/admin/sales", admin.token, sale, headers)));
    const statuses = [a!.status, b!.status];
    expect(statuses).toContain(201);
    const again = await orderOf(await post("/admin/sales", admin.token, sale, headers));
    expect(again).toMatchObject({ status: "paid", customer: null, invoice: { total: 10000 } });
    expect(await db.prepare("SELECT stock FROM products WHERE id = ?").bind(wax).first("stock")).toBe(3);
    expect(await fieldOf(await post("/admin/sales", admin.token, { ...sale, tendered: 9000 }))).toBe("tendered");
  });

  it("lists what waits for cash, and finds an order by any of its numbers", async () => {
    const order = await orderOf(await book({ expectedTotal: 25000 }));
    const list = async (query: string) => (await read<{ items: Order[] }>(`/admin/orders?${query}`)).items.map((o) => o.id);
    expect(await list("view=due")).not.toContain(order.id);
    await wash(order);
    expect(await list("view=due")).toContain(order.id);
    const paid = await orderOf(await post(`/admin/orders/${order.id}/pay`, admin.token, { tendered: 25000 }));
    expect(await list("view=due")).not.toContain(order.id);
    for (const number of [paid.number, paid.wash!.number, paid.invoice!.number]) expect(await list(`view=paid&q=${number}`)).toContain(order.id);
  });
});

describe("customers", () => {
  it("finds by part of a name or phone, and pages through the rest", async () => {
    await db.prepare("UPDATE users SET full_name = '100% Zainab_' WHERE id = ?").bind(customer.user.id).run();
    const find = async (q: string) => (await read<{ items: { id: string }[] }>(`/admin/customers?q=${encodeURIComponent(q)}`)).items.map((u) => u.id);
    expect(await find("zainab_")).toEqual([customer.user.id]);
    expect(await find("0% z")).toEqual([customer.user.id]);
    expect(await find("%%")).toEqual([]);
    expect(await find(customer.user.phone.slice(-7))).toEqual([customer.user.id]);
    for (let i = 0; i < 22; i++) await post("/admin/customers", admin.token, { fullName: "Page Er", phone: newPhone() });
    const page = await read<{ items: { id: string }[]; nextCursor: string }>("/admin/customers");
    const next = await read<{ items: { id: string }[] }>(`/admin/customers?cursor=${page.nextCursor}`);
    expect(page.items).toHaveLength(20);
    expect(page.items.map((u) => u.id)).not.toContain(next.items[0]!.id);
  });

  it("ends the old sessions when the manager changes the phone", async () => {
    const other = await register(), path = `/customers/${customer.user.id}`;
    expect(await errorOf(await put(path, { fullName: "Sara", phone: other.user.phone }))).toEqual([409, "PHONE_IN_USE"]);
    expect((await put(path, { fullName: "Sara N", phone: customer.user.phone })).status).toBe(204);
    expect((await call("GET", "/v1/me", { token: customer.token })).status).toBe(200);
    expect((await put(path, { fullName: "Sara N", phone: newPhone() })).status).toBe(204);
    expect((await call("GET", "/v1/me", { token: customer.token })).status).toBe(401);
  });

  it("corrects stamps with a reason, once, never below zero, and keeps the reason from the customer", async () => {
    const path = `/admin/customers/${customer.user.id}/loyalty`, headers = key(), body = { delta: 3, reason: "washes before the app" };
    await Promise.all([1, 2].map(() => post(path, admin.token, body, headers)));
    expect(await read(`/admin/customers/${customer.user.id}`)).toMatchObject({ loyalty: { stamps: 3, history: [{ reason: body.reason }] }, customer: { hasAccount: true } });
    expect(await fieldOf(await post(path, admin.token, { delta: 1 }))).toBe("reason");
    expect(await errorOf(await post(path, admin.token, { delta: -4, reason: "mistake" }))).toEqual([409, "NOT_ENOUGH_WASHES"]);
    const { history } = await read<{ history: object[] }>("/loyalty", customer.token);
    expect(history[0]).not.toHaveProperty("reason");
    expect(await db.prepare("SELECT count(*) AS n FROM audit_log WHERE action = 'loyalty.corrected' AND entity_id = ?").bind(customer.user.id).first("n")).toBe(1);
  });

  it("edits a car, but not one in the queue", async () => {
    const path = `/customers/${customer.user.id}/vehicles/${car}`;
    expect((await put(path, vehicle())).status).toBe(204);
    await orderOf(await book({ expectedTotal: 25000 }));
    expect(await errorOf(await put(path, vehicle()))).toEqual([409, "VEHICLE_BUSY"]);
  });
});

describe("settings", () => {
  const settings = async () => (await read<{ settings: Record<string, unknown> & { hours: { weekday: number; open: boolean }[] } }>("/admin/station")).settings;

  it("saves hours, breaks and closures, and names the bookings left outside them", async () => {
    const order = await orderOf(await book({ expectedTotal: 25000 })), before = await settings(), day = isoDay(dayOf(order.wash!.start));
    const saved = await made<{ settings: object; outsideHours: Order[] }>(await put("/station",
      { ...before, breaks: [{ weekday: 1, startsMin: 720, endsMin: 780 }], closures: [{ firstDay: day, lastDay: day, reason: "عطلة" }] }));
    expect(saved).toMatchObject({ settings: { breaks: [{ weekday: 1 }], closures: [{ firstDay: day }] }, outsideHours: [{ id: order.id }] });
    expect((await read<{ days: { day: string }[] }>("/slots?class=sedan&services=full")).days.map((d) => d.day)).not.toContain(day);
    expect((await made<{ outsideHours: Order[] }>(await put("/station", before))).outsideHours).toEqual([]);
  });

  it("refuses what cannot be a timetable", async () => {
    const good = await settings();
    const wrong = async (more: object) => fieldOf(await put("/station", { ...good, ...more }));
    expect(await wrong({ hours: good.hours.slice(1) })).toBe("hours");
    expect(await wrong({ hours: good.hours.map((h) => ({ ...h, open: true, opensMin: 600, closesMin: 500 })) })).toBe("hours");
    expect(await wrong({ breaks: [{ weekday: 1, startsMin: 700, endsMin: 700 }] })).toBe("breaks");
    expect(await wrong({ closures: [{ firstDay: "2026-02-30", lastDay: "2026-03-01" }] })).toBe("closures");
    expect(await wrong({ slotStepMin: 7 })).toBe("slotStepMin");
    expect(await settings()).toEqual(good);
  });

  it("still finds a place when breaks leave no gap long enough", () => {
    const breaks = Array.from({ length: 7 }, (_, weekday) => [0, 6, 12, 18].map((h) => ({ weekday, startsMin: h * 60, endsMin: h * 60 + 60 }))).flat();
    const station: Station = { paused: false, stepMin: 15, graceMin: 10, daysAhead: 14, hours: [], breaks, closures: [] };
    expect(firstFit(station, [], 1_800_000_000, 6 * 3600)).toBeGreaterThan(1_800_000_000);
  });
});

describe("services", () => {
  const service = (more = {}) => ({ position: 9, icon: "star", name: text3("Seats"), description: text3("Deep clean"), active: true, isWash: false,
    imageIds: [], prices: { sedan: { price: 30000, durationMin: 45 } }, ...more });

  it("adds a service with prices and a picture, and hides it again", async () => {
    const png = new Uint8Array([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 1]);
    const picture = await made<{ id: string }>(await call("POST", "/v1/media?purpose=service", { token: admin.token, body: png }));
    const { id } = await made<{ id: string }>(await post("/admin/services", admin.token, service({ imageIds: [picture.id] })));
    const listed = async () => (await read<{ services: { id: string }[] }>("/catalog")).services.find((s) => s.id === id);
    expect(await listed()).toMatchObject({ prices: { sedan: { price: 30000, durationMin: 45 } }, imageIds: [picture.id], isWash: false });
    expect(await priced({ serviceIds: [id] })).toMatchObject({ total: 30000 });
    await put(`/services/${id}`, service({ active: false }));
    expect(await listed()).toBeUndefined();
    expect(await errorOf(await quote({ serviceIds: [id] }))).toEqual([409, "SERVICE_UNAVAILABLE"]);
  });

  it("changes nothing when any part is wrong", async () => {
    const full = async () => (await read<{ items: { id: string }[] }>("/admin/services")).items.find((s) => s.id === "full");
    const before = await full();
    for (const [field, value] of Object.entries({ prices: { tank: { price: 1, durationMin: 10 } }, icon: "rocket", imageIds: ["nothing"], name: { ar: "x" } }))
      expect(await fieldOf(await put("/services/full", service({ [field]: value }))), field).toBe(field);
    expect(await full()).toEqual(before);
  });
});

describe("till and reports", () => {
  it("adds up exactly what was received", async () => {
    const report = () => read<Record<string, number> & { days: { sales: number }[]; services: object[]; products: object[]; promotions: object[] }>(
      `/admin/reports?from=${today()}&to=${today()}`);
    const before = await report(), wax = await product(9);
    await addOffer({ code: "SUM", kind: "amount", value: 5000 });
    const order = await orderOf(await book({ products: [{ id: wax, quantity: 1 }], coupon: "SUM", expectedTotal: 25000 }));
    await wash(order);
    expect((await report()).sales).toBe(before.sales);
    await made(await post(`/admin/orders/${order.id}/pay`, admin.token, { tendered: 30000 }));
    const after = await report();
    expect(after.sales! - before.sales!).toBe(25000);
    expect(after.discount! - before.discount!).toBe(5000);
    expect(after.days).toHaveLength(1);
    expect(after.days[0]!.sales).toBe(after.sales);
    expect(after.promotions).toContainEqual({ name: text3("Offer"), code: "SUM", quantity: 1, amount: 5000 });
    expect(after.products).toContainEqual({ name: text3("Wax"), quantity: 1, amount: 5000 });

    const till = await read<{ items: { amount: number; orderId: string }[] }>(`/admin/payments?from=${today()}&to=${today()}`);
    expect(till.items.find((p) => p.orderId === order.id)).toMatchObject({ amount: 25000, tendered: 30000 });
    const overview = await read<Record<"today" | "week" | "month", { sales: number }>>("/admin/overview");
    expect(overview.today.sales).toBe(after.sales);
    expect(overview.week.sales).toBeGreaterThanOrEqual(after.sales!);

    await made(await post(`/orders/${order.id}/review`, customer.token, { stars: 4, comment: "جيد" }));
    expect(await read("/admin/reviews")).toMatchObject({ items: [{ stars: 4, orderId: order.id }] });
  });

  it("wants a real range of days", async () => {
    for (const query of ["", "from=2026-02-30&to=2026-03-01", "from=2026-03-02&to=2026-03-01", "from=2020-01-01&to=2026-01-01"])
      expect((await call("GET", `/v1/admin/reports?${query}`, { token: admin.token })).status, query).toBe(400);
  });
});

describe("messages to customers", () => {
  it("reaches every account once, in its language, at its time", async () => {
    const kurdish = await register();
    await call("PATCH", "/v1/me", { token: kurdish.token, body: { locale: "ckb" } });
    const inbox = (session: Session) => read<{ unread: number; items: { title: string; isRead: boolean }[] }>("/notifications", session.token);
    const message = { title: { ar: "عرض", en: "Offer", ckb: "داشکاندن" }, body: text3("Today") };
    const later = await made<{ id: string }>(await post("/admin/campaigns", admin.token, { ...message, sendAt: Math.floor(Date.now() / 1000) + 3600 }));
    expect((await inbox(customer)).items).toEqual([]);
    await db.prepare("UPDATE campaigns SET send_at = 1 WHERE id = ?").bind(later.id).run();
    await Promise.all([sendCampaigns(db), sendCampaigns(db)]);
    expect(await inbox(customer)).toMatchObject({ unread: 1, items: [{ title: "عرض", isRead: false }] });
    expect((await inbox(kurdish)).items).toMatchObject([{ title: "داشکاندن" }]);
    await call("POST", "/v1/notifications/read", { token: customer.token });
    expect(await inbox(customer)).toMatchObject({ unread: 0, items: [{ isRead: true }] });
    const { items } = await read<{ items: { id: string; recipients: number; readers: number }[] }>("/admin/campaigns");
    expect(items.find((c) => c.id === later.id)).toMatchObject({ status: "sent", readers: 1 });
    expect(await errorOf(await post(`/admin/campaigns/${later.id}/cancel`, admin.token))).toEqual([409, "BAD_TRANSITION"]);
  });

  it("does not send the same message twice for a second press, and can be called off before its time", async () => {
    const message = { title: text3("Eid"), body: text3("Open"), sendAt: Math.floor(Date.now() / 1000) + 3600 };
    const { id } = await made<{ id: string }>(await post("/admin/campaigns", admin.token, message));
    await post("/admin/campaigns", admin.token, message);
    expect(await db.prepare("SELECT count(*) AS n FROM campaigns WHERE title_json LIKE '%Eid%'").first("n")).toBe(1);
    expect((await post(`/admin/campaigns/${id}/cancel`, admin.token)).status).toBe(204);
  });
});

it("keeps every management route for the manager", async () => {
  for (const path of ["reports", "overview", "payments", "reviews", "services", "products", "promotions", "campaigns", "station", "orders", "customers", "slots"]) {
    expect((await call("GET", `/v1/admin/${path}`, { token: customer.token })).status, path).toBe(403);
    expect((await call("GET", `/v1/admin/${path}`)).status, path).toBe(401);
  }
});
