CREATE TABLE station (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  timezone TEXT NOT NULL DEFAULT 'Asia/Baghdad',
  bookings_paused INTEGER NOT NULL DEFAULT 0 CHECK (bookings_paused IN (0,1)),
  slot_step_min INTEGER NOT NULL DEFAULT 15 CHECK (slot_step_min IN (5,10,15,20,30,60)),
  late_grace_min INTEGER NOT NULL DEFAULT 10 CHECK (late_grace_min BETWEEN 0 AND 120),
  reminder_min INTEGER NOT NULL DEFAULT 60 CHECK (reminder_min BETWEEN 5 AND 1440),
  booking_days_ahead INTEGER NOT NULL DEFAULT 14 CHECK (booking_days_ahead BETWEEN 1 AND 60),
  updated_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
INSERT INTO station (id) VALUES (1);

-- weekday: 0 Sunday .. 6 Saturday. Minutes count from local midnight.
-- Every day starts closed: the manager enters the real hours.
CREATE TABLE working_hours (
  weekday INTEGER PRIMARY KEY CHECK (weekday BETWEEN 0 AND 6),
  is_open INTEGER NOT NULL DEFAULT 0 CHECK (is_open IN (0,1)),
  opens_min INTEGER, closes_min INTEGER,
  CHECK (is_open = 0 OR (opens_min >= 0 AND closes_min <= 1440 AND opens_min < closes_min
         AND opens_min IS NOT NULL AND closes_min IS NOT NULL))
) STRICT;
INSERT INTO working_hours (weekday) VALUES (0),(1),(2),(3),(4),(5),(6);

CREATE TABLE breaks (
  id TEXT PRIMARY KEY,
  weekday INTEGER NOT NULL REFERENCES working_hours(weekday),
  starts_min INTEGER NOT NULL, ends_min INTEGER NOT NULL,
  CHECK (starts_min >= 0 AND ends_min <= 1440 AND starts_min < ends_min)
) STRICT;

CREATE TABLE closures (
  id TEXT PRIMARY KEY,
  first_day TEXT NOT NULL CHECK (first_day GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  last_day TEXT NOT NULL CHECK (last_day GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  reason TEXT,
  CHECK (first_day <= last_day)
) STRICT;

CREATE TABLE services (
  id TEXT PRIMARY KEY,
  position INTEGER NOT NULL,
  icon TEXT NOT NULL,
  name_ar TEXT NOT NULL, name_en TEXT NOT NULL, name_ckb TEXT NOT NULL,
  description_ar TEXT NOT NULL DEFAULT '', description_en TEXT NOT NULL DEFAULT '', description_ckb TEXT NOT NULL DEFAULT '',
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  updated_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
INSERT INTO services (id,position,icon,name_ar,name_en,name_ckb) VALUES
  ('exterior',1,'car','غسل خارجي','Exterior wash','شوشتنی دەرەوە'),
  ('interior',2,'seat','غسل داخلي','Interior wash','شوشتنی ناوەوە'),
  ('full',3,'drop','غسل كامل','Full wash','شوشتنی تەواو'),
  ('engine',4,'engine','غسل المحرك','Engine wash','شوشتنی بزوێنەر'),
  ('interior_detail',5,'star','تنظيف وتلميع داخلي','Interior detailing','پاککردنەوە و بریسکەدارکردنی ناوەوە'),
  ('body_polish',6,'shield','تلميع وحماية البودي','Body polish and protection','بریسکەدارکردن و پاراستنی بۆدی');

-- No row means the manager has not priced that service for that class yet: it cannot be booked.
CREATE TABLE service_prices (
  service_id TEXT NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  class_code TEXT NOT NULL REFERENCES vehicle_classes(code),
  price INTEGER NOT NULL CHECK (price >= 0),
  duration_min INTEGER NOT NULL CHECK (duration_min BETWEEN 5 AND 720),
  PRIMARY KEY (service_id, class_code)
) STRICT, WITHOUT ROWID;

CREATE TABLE service_media (
  service_id TEXT NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  media_id TEXT NOT NULL REFERENCES media(id),
  position INTEGER NOT NULL,
  PRIMARY KEY (service_id, media_id)
) STRICT, WITHOUT ROWID;
