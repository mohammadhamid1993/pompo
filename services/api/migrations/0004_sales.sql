CREATE TABLE products (
  id TEXT PRIMARY KEY,
  name_ar TEXT NOT NULL, name_en TEXT NOT NULL, name_ckb TEXT NOT NULL,
  description_ar TEXT NOT NULL DEFAULT '', description_en TEXT NOT NULL DEFAULT '', description_ckb TEXT NOT NULL DEFAULT '',
  category TEXT NOT NULL,
  price INTEGER NOT NULL CHECK (price >= 0),
  -- Written only by the stock_movements trigger. The CHECK is what stops overselling.
  stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  low_stock_at INTEGER NOT NULL DEFAULT 3 CHECK (low_stock_at >= 0),
  image_id TEXT REFERENCES media(id),
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  updated_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;

CREATE TABLE promotions (
  id TEXT PRIMARY KEY,
  -- NULL code: an offer applied to everyone. Otherwise a coupon the customer types.
  code TEXT UNIQUE CHECK (code IS NULL OR (code = upper(code) AND length(code) BETWEEN 3 AND 20)),
  name_ar TEXT NOT NULL, name_en TEXT NOT NULL, name_ckb TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('percent','amount')),
  value INTEGER NOT NULL CHECK (value > 0),
  weekday INTEGER CHECK (weekday BETWEEN 0 AND 6),
  starts_at INTEGER, ends_at INTEGER,
  max_uses INTEGER CHECK (max_uses > 0),
  max_uses_per_user INTEGER CHECK (max_uses_per_user > 0),
  min_total INTEGER NOT NULL DEFAULT 0 CHECK (min_total >= 0),
  applies_to TEXT NOT NULL DEFAULT 'all' CHECK (applies_to IN ('all','services','products','selected')),
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  CHECK (kind <> 'percent' OR value <= 100),
  CHECK (starts_at IS NULL OR ends_at IS NULL OR starts_at < ends_at)
) STRICT;
CREATE TABLE promotion_targets (
  promotion_id TEXT NOT NULL REFERENCES promotions(id) ON DELETE CASCADE,
  service_id TEXT REFERENCES services(id),
  product_id TEXT REFERENCES products(id),
  CHECK ((service_id IS NULL) <> (product_id IS NULL)),
  UNIQUE (promotion_id, service_id), UNIQUE (promotion_id, product_id)
) STRICT;

CREATE TABLE orders (
  id TEXT PRIMARY KEY,
  number INTEGER NOT NULL UNIQUE,
  -- NULL: a product sale at the counter to someone without an account.
  user_id TEXT REFERENCES users(id),
  job_id TEXT UNIQUE REFERENCES wash_jobs(id),
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','paid','cancelled')),
  subtotal INTEGER NOT NULL CHECK (subtotal >= 0),
  discount INTEGER NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND subtotal),
  free_wash_value INTEGER NOT NULL DEFAULT 0 CHECK (free_wash_value >= 0),
  total INTEGER NOT NULL CHECK (total = subtotal - discount - free_wash_value AND total >= 0),
  promotion_id TEXT REFERENCES promotions(id),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  closed_at INTEGER
) STRICT;
CREATE INDEX orders_user ON orders(user_id, created_at DESC);
CREATE INDEX orders_status ON orders(status, created_at DESC);
CREATE TRIGGER order_transition BEFORE UPDATE OF status ON orders
WHEN OLD.status <> NEW.status AND OLD.status <> 'open' BEGIN SELECT RAISE(ABORT,'BAD_TRANSITION'); END;
CREATE TRIGGER order_paid_needs_payment BEFORE UPDATE OF status ON orders
WHEN NEW.status = 'paid' AND NOT EXISTS (SELECT 1 FROM payments WHERE order_id = NEW.id)
BEGIN SELECT RAISE(ABORT,'NOT_PAID'); END;

CREATE TABLE order_items (
  id TEXT PRIMARY KEY,
  order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  service_id TEXT REFERENCES services(id),
  product_id TEXT REFERENCES products(id),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price INTEGER NOT NULL CHECK (unit_price >= 0),
  CHECK ((service_id IS NULL) <> (product_id IS NULL)),
  CHECK (service_id IS NULL OR quantity = 1),
  UNIQUE (order_id, service_id), UNIQUE (order_id, product_id)
) STRICT;

-- Cash only, once per order. Rows never change: this is the till.
CREATE TABLE payments (
  id TEXT PRIMARY KEY,
  order_id TEXT NOT NULL UNIQUE REFERENCES orders(id),
  method TEXT NOT NULL DEFAULT 'cash' CHECK (method = 'cash'),
  amount INTEGER NOT NULL CHECK (amount >= 0),
  tendered INTEGER NOT NULL CHECK (tendered >= amount),
  received_by TEXT NOT NULL REFERENCES users(id),
  received_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE INDEX payments_time ON payments(received_at);
CREATE TRIGGER payment_matches_order BEFORE INSERT ON payments
WHEN NOT EXISTS (SELECT 1 FROM orders WHERE id = NEW.order_id AND status = 'open' AND total = NEW.amount)
BEGIN SELECT RAISE(ABORT,'PAYMENT_MISMATCH'); END;
CREATE TRIGGER payments_no_update BEFORE UPDATE ON payments BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;
CREATE TRIGGER payments_no_delete BEFORE DELETE ON payments BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;

CREATE TABLE invoices (
  id TEXT PRIMARY KEY,
  number INTEGER NOT NULL UNIQUE,
  order_id TEXT NOT NULL UNIQUE REFERENCES orders(id),
  -- Names, prices and discounts as sold, so later edits never rewrite an old invoice.
  snapshot_json TEXT NOT NULL,
  issued_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE TRIGGER invoice_needs_paid_order BEFORE INSERT ON invoices
WHEN NOT EXISTS (SELECT 1 FROM orders WHERE id = NEW.order_id AND status = 'paid')
BEGIN SELECT RAISE(ABORT,'NOT_PAID'); END;
CREATE TRIGGER invoices_no_update BEFORE UPDATE ON invoices BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;
CREATE TRIGGER invoices_no_delete BEFORE DELETE ON invoices BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;

CREATE TABLE promotion_uses (
  order_id TEXT PRIMARY KEY REFERENCES orders(id),
  promotion_id TEXT NOT NULL REFERENCES promotions(id),
  user_id TEXT REFERENCES users(id),
  amount INTEGER NOT NULL CHECK (amount >= 0),
  used_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE INDEX promotion_uses_by ON promotion_uses(promotion_id, user_id);
CREATE TRIGGER promotion_limits BEFORE INSERT ON promotion_uses
WHEN NOT EXISTS (
  SELECT 1 FROM promotions p WHERE p.id = NEW.promotion_id AND p.is_active = 1
    AND (p.starts_at IS NULL OR p.starts_at <= NEW.used_at)
    AND (p.ends_at IS NULL OR p.ends_at > NEW.used_at)
    AND (p.max_uses IS NULL OR (SELECT count(*) FROM promotion_uses u WHERE u.promotion_id = p.id) < p.max_uses)
    AND (p.max_uses_per_user IS NULL OR (NEW.user_id IS NOT NULL AND
         (SELECT count(*) FROM promotion_uses u WHERE u.promotion_id = p.id AND u.user_id = NEW.user_id) < p.max_uses_per_user)))
BEGIN SELECT RAISE(ABORT,'PROMOTION_UNAVAILABLE'); END;

CREATE TABLE stock_movements (
  id TEXT PRIMARY KEY,
  product_id TEXT NOT NULL REFERENCES products(id),
  kind TEXT NOT NULL CHECK (kind IN ('restock','sale','sale_return','correction')),
  delta INTEGER NOT NULL CHECK (delta <> 0),
  order_item_id TEXT REFERENCES order_items(id),
  reason TEXT,
  created_by TEXT REFERENCES users(id),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  CHECK (kind NOT IN ('sale','sale_return') OR order_item_id IS NOT NULL),
  CHECK (kind <> 'sale' OR delta < 0),
  CHECK (kind NOT IN ('restock','sale_return') OR delta > 0),
  CHECK (kind <> 'correction' OR length(trim(reason)) > 0),
  UNIQUE (order_item_id, kind)
) STRICT;
CREATE INDEX stock_movements_product ON stock_movements(product_id, created_at DESC);
CREATE TRIGGER stock_return_needs_sale BEFORE INSERT ON stock_movements
WHEN NEW.kind = 'sale_return' AND NOT EXISTS (
  SELECT 1 FROM stock_movements WHERE order_item_id = NEW.order_item_id AND kind = 'sale' AND delta = -NEW.delta)
BEGIN SELECT RAISE(ABORT,'NO_SALE_TO_RETURN'); END;
CREATE TRIGGER stock_apply AFTER INSERT ON stock_movements
BEGIN UPDATE products SET stock = stock + NEW.delta, updated_at = unixepoch() WHERE id = NEW.product_id; END;
CREATE TRIGGER stock_no_update BEFORE UPDATE ON stock_movements BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;
CREATE TRIGGER stock_no_delete BEFORE DELETE ON stock_movements BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;

-- Balance is the sum of delta. Nine paid washes, then the redeemed one starts a new round.
CREATE TABLE loyalty_entries (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id),
  kind TEXT NOT NULL CHECK (kind IN ('earn','redeem','correction')),
  delta INTEGER NOT NULL,
  job_id TEXT UNIQUE REFERENCES wash_jobs(id),
  reason TEXT,
  created_by TEXT REFERENCES users(id),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  CHECK (kind <> 'earn' OR (delta = 1 AND job_id IS NOT NULL)),
  CHECK (kind <> 'redeem' OR (delta = -9 AND job_id IS NOT NULL)),
  CHECK (kind <> 'correction' OR (delta <> 0 AND length(trim(reason)) > 0 AND created_by IS NOT NULL AND job_id IS NULL))
) STRICT;
CREATE INDEX loyalty_user ON loyalty_entries(user_id, created_at DESC);
CREATE TRIGGER loyalty_earn_rule BEFORE INSERT ON loyalty_entries
WHEN NEW.kind = 'earn' AND NOT EXISTS (
  SELECT 1 FROM wash_jobs j JOIN orders o ON o.job_id = j.id
  WHERE j.id = NEW.job_id AND j.user_id = NEW.user_id AND j.status = 'completed'
    AND o.status = 'paid' AND o.free_wash_value = 0)
BEGIN SELECT RAISE(ABORT,'WASH_NOT_PAID'); END;
CREATE TRIGGER loyalty_not_negative BEFORE INSERT ON loyalty_entries
WHEN NEW.delta < 0 AND (SELECT coalesce(sum(delta),0) FROM loyalty_entries WHERE user_id = NEW.user_id) + NEW.delta < 0
BEGIN SELECT RAISE(ABORT,'NOT_ENOUGH_WASHES'); END;
CREATE TRIGGER loyalty_no_update BEFORE UPDATE ON loyalty_entries BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;
CREATE TRIGGER loyalty_no_delete BEFORE DELETE ON loyalty_entries BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;
