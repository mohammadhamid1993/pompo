import { env } from "cloudflare:workers";
import { beforeEach, describe, expect, it } from "vitest";

const db = env.DB;
const run = (sql: string, ...args: (string | number | null)[]) => db.prepare(sql).bind(...args);
const id = () => crypto.randomUUID();
let sequence = 0;
let customer: string, vehicle: string, admin: string;

const newUser = async (role = "customer") => {
  const user = id();
  await run("INSERT INTO users (id,role,full_name,phone,qr_token) VALUES (?,?,?,?,?)",
    user, role, "Test Person", `+964770${String(++sequence).padStart(7, "0")}`, id()).run();
  return user;
};
const newVehicle = (owner: string, plate: string, vehicleId = id()) =>
  run("INSERT INTO vehicles (id,user_id,class_code,make,model,year,color,plate,plate_key) VALUES (?,?,'sedan','Kia','Rio',2020,'white',?,?)",
    vehicleId, owner, plate, plate);
const newJob = (start: number, end: number, source = "booking", jobId = id()) =>
  run("INSERT INTO wash_jobs (id,number,source,user_id,vehicle_id,class_code,slot_start,slot_end,promised_start) VALUES (?,?,?,?,?,'sedan',?,?,?)",
    jobId, ++sequence, source, customer, vehicle, start, end, start);
const start = (job: string) => run("UPDATE wash_jobs SET status='washing', started_at=100 WHERE id=?", job);
const complete = (job: string) => run("UPDATE wash_jobs SET status='completed', completed_at=200 WHERE id=?", job);
const newOrder = (total: number, job: string | null = null, orderId = id()) =>
  run("INSERT INTO orders (id,number,user_id,job_id,subtotal,total) VALUES (?,?,?,?,?,?)", orderId, ++sequence, customer, job, total, total);
const pay = (order: string, amount: number) => [
  run("INSERT INTO payments (id,order_id,amount,tendered,received_by) VALUES (?,?,?,?,?)", id(), order, amount, amount, admin),
  run("UPDATE orders SET status='paid', closed_at=1 WHERE id=?", order),
];
const earn = (job: string) =>
  run("INSERT INTO loyalty_entries (id,user_id,kind,delta,job_id) VALUES (?,?,'earn',1,?)", id(), customer, job);
const count = async (sql: string, ...args: string[]) => (await run(sql, ...args).first<{ n: number }>())!.n;

beforeEach(async () => {
  await db.prepare("UPDATE wash_jobs SET status='cancelled', cancelled_at=1, cancelled_by='admin' WHERE status='waiting'").run();
  await db.prepare("UPDATE wash_jobs SET status='completed', completed_at=started_at WHERE status='washing'").run();
  customer = await newUser();
  vehicle = id();
  await newVehicle(customer, `P${++sequence}`, vehicle).run();
  admin = (await db.prepare("SELECT id FROM users WHERE role='admin'").first<{ id: string }>())?.id ?? await newUser("admin");
});

describe("the single lane", () => {
  it("refuses overlapping cars, whatever their source, and allows back to back", async () => {
    await newJob(1000, 2000).run();
    await expect(newJob(1500, 2500).run()).rejects.toThrow("SLOT_TAKEN");
    await expect(newJob(1200, 1300, "walk_in").run()).rejects.toThrow("SLOT_TAKEN");
    await newJob(2000, 3000, "walk_in").run();
  });

  it("gives a contested slot to exactly one of twenty simultaneous requests", async () => {
    const results = await Promise.allSettled(Array.from({ length: 20 }, () => newJob(5000, 6000).run()));
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
  });

  it("frees the slot on cancellation and checks it again when a late car moves", async () => {
    const [first, second] = [id(), id()];
    await newJob(1000, 2000, "booking", first).run();
    await newJob(2000, 3000, "booking", second).run();
    await expect(run("UPDATE wash_jobs SET slot_start=2500, slot_end=3500 WHERE id=?", first).run()).rejects.toThrow("SLOT_TAKEN");
    await run("UPDATE wash_jobs SET slot_start=3000, slot_end=4000, moved_late_at=1 WHERE id=?", first).run();
    await run("UPDATE wash_jobs SET status='cancelled', cancelled_at=1, cancelled_by='customer' WHERE id=?", second).run();
    await newJob(2000, 3000).run();
  });

  it("never has two cars washing", async () => {
    const [a, b] = [id(), id()];
    await db.batch([newJob(1000, 2000, "booking", a), newJob(2000, 3000, "booking", b)]);
    await start(a).run();
    await expect(start(b).run()).rejects.toThrow("UNIQUE");
  });

  it("never completes a car that was not washed, nor reopens a finished one", async () => {
    const job = id();
    await newJob(1000, 2000, "booking", job).run();
    await expect(complete(job).run()).rejects.toThrow("BAD_TRANSITION");
    await start(job).run();
    await complete(job).run();
    await expect(run("UPDATE wash_jobs SET status='waiting' WHERE id=?", job).run()).rejects.toThrow("BAD_TRANSITION");
  });
});

describe("cash and loyalty", () => {
  const paidWash = async (amount = 25000) => {
    const [job, order] = [id(), id()];
    await newJob(1000, 2000, "walk_in", job).run();
    await start(job).run();
    await complete(job).run();
    await db.batch([newOrder(amount, job, order), ...pay(order, amount), earn(job)]);
    return { job, order };
  };

  it("counts a wash once, and only after completion and payment", async () => {
    const [job, order] = [id(), id()];
    await newJob(1000, 2000, "booking", job).run();
    await start(job).run();
    await expect(earn(job).run()).rejects.toThrow("WASH_NOT_PAID");
    await complete(job).run();
    await newOrder(25000, job, order).run();
    await expect(earn(job).run()).rejects.toThrow("WASH_NOT_PAID");
    await db.batch(pay(order, 25000));
    await earn(job).run();
    await expect(earn(job).run()).rejects.toThrow("UNIQUE");
  });

  it("rolls the whole sale back when one step fails", async () => {
    const [job, order] = [id(), id()];
    await newJob(1000, 2000, "booking", job).run(); // still waiting, so earning must fail
    await expect(db.batch([newOrder(9000, job, order), ...pay(order, 9000), earn(job)])).rejects.toThrow("WASH_NOT_PAID");
    expect(await count("SELECT count(*) n FROM orders WHERE id=?", order)).toBe(0);
    expect(await count("SELECT count(*) n FROM payments WHERE order_id=?", order)).toBe(0);
  });

  it("needs nine paid washes for a free one, then starts again from zero", async () => {
    const redeem = (job: string) => run("INSERT INTO loyalty_entries (id,user_id,kind,delta,job_id) VALUES (?,?,'redeem',-9,?)", id(), customer, job);
    const tenth = id();
    for (let i = 0; i < 8; i++) await paidWash();
    await newJob(1000, 2000, "booking", tenth).run();
    await expect(redeem(tenth).run()).rejects.toThrow("NOT_ENOUGH_WASHES");
    await run("UPDATE wash_jobs SET status='cancelled', cancelled_at=1, cancelled_by='admin' WHERE id=?", tenth).run();
    await paidWash();
    const free = id();
    await newJob(1000, 2000, "booking", free).run();
    await redeem(free).run();
    expect(await count("SELECT sum(delta) n FROM loyalty_entries WHERE user_id=?", customer)).toBe(0);
    await start(free).run();
    await complete(free).run();
    await expect(earn(free).run()).rejects.toThrow(); // the free wash earns nothing
  });

  it("requires a reason and an author for a correction", async () => {
    await expect(run("INSERT INTO loyalty_entries (id,user_id,kind,delta) VALUES (?,?,'correction',1)", id(), customer).run()).rejects.toThrow("CHECK");
    await run("INSERT INTO loyalty_entries (id,user_id,kind,delta,reason,created_by) VALUES (?,?,'correction',1,'missed',?)", id(), customer, admin).run();
  });

  it("takes cash once, for the exact total, and never edits the till", async () => {
    const { order } = await paidWash();
    await expect(pay(order, 25000)[0]!.run()).rejects.toThrow();
    const other = id();
    await newOrder(5000, null, other).run();
    await expect(pay(other, 4000)[0]!.run()).rejects.toThrow("PAYMENT_MISMATCH");
    await expect(run("UPDATE orders SET status='paid' WHERE id=?", other).run()).rejects.toThrow("NOT_PAID");
    await expect(run("DELETE FROM payments WHERE order_id=?", order).run()).rejects.toThrow("APPEND_ONLY");
    await expect(run("UPDATE payments SET amount=1 WHERE order_id=?", order).run()).rejects.toThrow("APPEND_ONLY");
  });
});

describe("stock and promotions", () => {
  const product = async (stock: number) => {
    const p = id();
    await db.batch([
      run("INSERT INTO products (id,name_ar,name_en,name_ckb,category,price) VALUES (?,'x','x','x','care',5000)", p),
      run("INSERT INTO stock_movements (id,product_id,kind,delta) VALUES (?,?,'restock',?)", id(), p, stock),
    ]);
    return p;
  };
  const sell = async (p: string, quantity: number) => {
    const [order, item] = [id(), id()];
    await db.batch([
      newOrder(5000 * quantity, null, order),
      run("INSERT INTO order_items (id,order_id,product_id,quantity,unit_price) VALUES (?,?,?,?,5000)", item, order, p, quantity),
      run("INSERT INTO stock_movements (id,product_id,kind,delta,order_item_id) VALUES (?,?,'sale',?,?)", id(), p, -quantity, item),
    ]);
    return item;
  };
  const giveBack = (p: string, item: string, quantity: number) =>
    run("INSERT INTO stock_movements (id,product_id,kind,delta,order_item_id) VALUES (?,?,'sale_return',?,?)", id(), p, quantity, item);
  const stock = (p: string) => count("SELECT stock n FROM products WHERE id=?", p);

  it("sells the last piece once under simultaneous orders", async () => {
    const p = await product(1);
    const results = await Promise.allSettled(Array.from({ length: 10 }, () => sell(p, 1)));
    expect(results.filter((r) => r.status === "fulfilled")).toHaveLength(1);
    expect(await stock(p)).toBe(0);
  });

  it("returns a cancelled sale once, for the quantity sold", async () => {
    const p = await product(5);
    const item = await sell(p, 2);
    await expect(giveBack(p, item, 3).run()).rejects.toThrow("NO_SALE_TO_RETURN");
    await giveBack(p, item, 2).run();
    await expect(giveBack(p, item, 2).run()).rejects.toThrow("UNIQUE");
    expect(await stock(p)).toBe(5);
  });

  it("enforces coupon limits per customer and overall", async () => {
    const promo = id();
    await run("INSERT INTO promotions (id,code,name_ar,name_en,name_ckb,kind,value,max_uses,max_uses_per_user) VALUES (?,?,'x','x','x','percent',20,2,1)", promo, `C${++sequence}`).run();
    const use = async (user: string | null) => {
      const order = id();
      await newOrder(1000, null, order).run();
      await run("INSERT INTO promotion_uses (order_id,promotion_id,user_id,amount) VALUES (?,?,?,200)", order, promo, user).run();
    };
    await use(customer);
    await expect(use(customer)).rejects.toThrow("PROMOTION_UNAVAILABLE");
    await expect(use(null)).rejects.toThrow("PROMOTION_UNAVAILABLE");
    await use(await newUser());
    await expect(use(await newUser())).rejects.toThrow("PROMOTION_UNAVAILABLE");
  });
});

describe("people and vehicles", () => {
  it("links a plate to one customer at a time", async () => {
    const other = await newUser();
    const plate = `Q${++sequence}`;
    await newVehicle(customer, plate).run();
    await expect(newVehicle(other, plate).run()).rejects.toThrow("UNIQUE");
    await run("UPDATE vehicles SET removed_at=1 WHERE plate_key=?", plate).run();
    await newVehicle(other, plate).run();
  });

  it("has one admin, valid phones, and an audit log nobody can rewrite", async () => {
    await expect(newUser("admin")).rejects.toThrow("UNIQUE");
    await expect(run("UPDATE users SET phone='0770' WHERE id=?", customer).run()).rejects.toThrow("CHECK");
    await run("INSERT INTO audit_log (actor_id,action,entity,entity_id) VALUES (?,'test','user',?)", admin, customer).run();
    await expect(db.prepare("DELETE FROM audit_log").run()).rejects.toThrow("APPEND_ONLY");
  });

  it("reviews only the customer's own completed wash, once", async () => {
    const job = id();
    const review = () => run("INSERT INTO reviews (job_id,user_id,stars) VALUES (?,?,5)", job, customer).run();
    await newJob(1000, 2000, "booking", job).run();
    await expect(review()).rejects.toThrow("WASH_NOT_COMPLETED");
    await start(job).run();
    await complete(job).run();
    await review();
    await expect(review()).rejects.toThrow("UNIQUE");
  });
});
