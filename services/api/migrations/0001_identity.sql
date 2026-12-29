-- Money is whole Iraqi dinars (INTEGER). Instants are unix seconds, UTC.
-- Ids are UUID text created by the API.

CREATE TABLE users (
  id TEXT PRIMARY KEY,
  role TEXT NOT NULL CHECK (role IN ('customer','admin')),
  full_name TEXT NOT NULL CHECK (length(trim(full_name)) BETWEEN 2 AND 80),
  phone TEXT NOT NULL UNIQUE CHECK (phone GLOB '+964[0-9]*' AND length(phone) = 14),
  -- NULL: a walk-in the manager registered, who has not opened an account yet.
  password_hash TEXT,
  locale TEXT NOT NULL DEFAULT 'ar' CHECK (locale IN ('ar','en','ckb')),
  -- What the customer QR code carries. Random, and replaceable.
  qr_token TEXT NOT NULL UNIQUE,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  updated_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE UNIQUE INDEX users_single_admin ON users(role) WHERE role = 'admin';
CREATE INDEX users_created ON users(role, created_at DESC);

CREATE TABLE sessions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  expires_at INTEGER NOT NULL,
  revoked_at INTEGER
) STRICT;
CREATE INDEX sessions_user ON sessions(user_id);

CREATE TABLE password_resets (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'requested' CHECK (status IN ('requested','issued','used','dismissed')),
  code_hash TEXT,
  code_expires_at INTEGER,
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 5),
  requested_at INTEGER NOT NULL DEFAULT (unixepoch()),
  issued_at INTEGER,
  used_at INTEGER,
  CHECK (status <> 'issued' OR (code_hash IS NOT NULL AND code_expires_at IS NOT NULL)),
  CHECK (status <> 'used' OR used_at IS NOT NULL)
) STRICT;
CREATE UNIQUE INDEX password_resets_one_open ON password_resets(user_id) WHERE status IN ('requested','issued');
CREATE INDEX password_resets_inbox ON password_resets(status, requested_at DESC);

CREATE TABLE vehicle_classes (
  code TEXT PRIMARY KEY,
  position INTEGER NOT NULL UNIQUE,
  name_ar TEXT NOT NULL, name_en TEXT NOT NULL, name_ckb TEXT NOT NULL
) STRICT;
INSERT INTO vehicle_classes VALUES
  ('sedan',1,'صغيرة (سيدان)','Small (sedan)','بچووک (سیدان)'),
  ('sedan_large',2,'متوسطة (سيدان كبيرة)','Medium (large sedan)','مامناوەند (سیدانی گەورە)'),
  ('suv_small',3,'SUV صغيرة','Small SUV','SUV بچووک'),
  ('suv_large',4,'SUV كبيرة','Large SUV','SUV گەورە'),
  ('pickup',5,'بيك أب','Pickup','پیکاپ'),
  ('van_bus',6,'فانات وباصات','Vans and buses','ڤان و پاس');

CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id),
  class_code TEXT NOT NULL REFERENCES vehicle_classes(code),
  make TEXT NOT NULL, model TEXT NOT NULL,
  year INTEGER NOT NULL CHECK (year BETWEEN 1950 AND 2100),
  color TEXT NOT NULL,
  plate TEXT NOT NULL,
  -- Upper case, Latin digits, no separators: what searches and uniqueness use.
  plate_key TEXT NOT NULL CHECK (length(plate_key) BETWEEN 2 AND 16),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  removed_at INTEGER
) STRICT;
-- A plate belongs to one customer at a time.
CREATE UNIQUE INDEX vehicles_plate ON vehicles(plate_key) WHERE removed_at IS NULL;
CREATE INDEX vehicles_user ON vehicles(user_id);

-- A customer entering a plate that is already linked opens a claim; the manager decides.
CREATE TABLE plate_claims (
  id TEXT PRIMARY KEY,
  plate_key TEXT NOT NULL,
  claimant_id TEXT NOT NULL REFERENCES users(id),
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  details_json TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','approved','rejected')),
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  decided_at INTEGER
) STRICT;
CREATE UNIQUE INDEX plate_claims_open ON plate_claims(plate_key, claimant_id) WHERE status = 'open';

CREATE TABLE audit_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  actor_id TEXT REFERENCES users(id),
  action TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  reason TEXT,
  before_json TEXT, after_json TEXT,
  created_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE INDEX audit_entity ON audit_log(entity, entity_id, id DESC);
CREATE TRIGGER audit_no_update BEFORE UPDATE ON audit_log BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;
CREATE TRIGGER audit_no_delete BEFORE DELETE ON audit_log BEGIN SELECT RAISE(ABORT,'APPEND_ONLY'); END;

-- A repeated request with the same key gets the first answer instead of running again.
CREATE TABLE idempotency_keys (
  actor_id TEXT NOT NULL,
  key TEXT NOT NULL,
  request_hash TEXT NOT NULL,
  response_status INTEGER NOT NULL,
  response_json TEXT NOT NULL,
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  PRIMARY KEY (actor_id, key)
) STRICT, WITHOUT ROWID;
CREATE INDEX idempotency_age ON idempotency_keys(created_at);

CREATE TABLE counters (name TEXT PRIMARY KEY, value INTEGER NOT NULL) STRICT;
INSERT INTO counters VALUES ('booking',1000),('invoice',1000),('order',1000);

-- Files live in R2; this is their index.
CREATE TABLE media (
  id TEXT PRIMARY KEY,
  r2_key TEXT NOT NULL UNIQUE,
  owner_id TEXT REFERENCES users(id),
  purpose TEXT NOT NULL CHECK (purpose IN ('service','product','wash_photo')),
  content_type TEXT NOT NULL CHECK (content_type IN ('image/webp','image/jpeg','image/png')),
  bytes INTEGER NOT NULL CHECK (bytes BETWEEN 1 AND 5242880),
  created_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
