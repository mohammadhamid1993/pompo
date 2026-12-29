CREATE TABLE devices (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  onesignal_id TEXT NOT NULL UNIQUE,
  platform TEXT NOT NULL CHECK (platform IN ('android','ios','web')),
  marketing_allowed INTEGER NOT NULL DEFAULT 1 CHECK (marketing_allowed IN (0,1)),
  last_seen_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE INDEX devices_user ON devices(user_id);

CREATE TABLE campaigns (
  id TEXT PRIMARY KEY,
  title_json TEXT NOT NULL, body_json TEXT NOT NULL,
  send_at INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled','sent','cancelled')),
  created_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;

-- Outbox: written in the same transaction as the event, sent afterwards.
-- dedupe_key names the event, so one event can never notify twice.
CREATE TABLE notifications (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  kind TEXT NOT NULL,
  dedupe_key TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL, body TEXT NOT NULL,
  data_json TEXT NOT NULL DEFAULT '{}',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','sent','failed','no_device')),
  attempts INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NOT NULL DEFAULT (unixepoch()),
  last_error TEXT,
  read_at INTEGER, sent_at INTEGER,
  created_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE INDEX notifications_due ON notifications(next_attempt_at) WHERE status = 'pending';
CREATE INDEX notifications_user ON notifications(user_id, created_at DESC);
