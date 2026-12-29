-- One row per limited key (an address, a phone, an account). The key is a hash:
-- no IP address or phone number is kept here.
CREATE TABLE rate_limits (
  key TEXT PRIMARY KEY,
  window_start INTEGER NOT NULL,
  count INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
CREATE INDEX rate_limits_age ON rate_limits(window_start);
CREATE INDEX sessions_expiry ON sessions(expires_at);
