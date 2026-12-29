-- One table for bookings and walk-ins, because they share one lane.
-- [slot_start, slot_end) is the lane time held for the car. It is a promise, not a record:
-- started_at and completed_at are what really happened.
CREATE TABLE wash_jobs (
  id TEXT PRIMARY KEY,
  number INTEGER NOT NULL UNIQUE,
  source TEXT NOT NULL CHECK (source IN ('booking','walk_in')),
  status TEXT NOT NULL DEFAULT 'waiting' CHECK (status IN ('waiting','washing','completed','cancelled')),
  user_id TEXT NOT NULL REFERENCES users(id),
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  class_code TEXT NOT NULL REFERENCES vehicle_classes(code),
  slot_start INTEGER NOT NULL,
  slot_end INTEGER NOT NULL,
  -- The time first agreed with the customer; kept when a late car moves to the end.
  promised_start INTEGER NOT NULL,
  moved_late_at INTEGER,
  created_at INTEGER NOT NULL DEFAULT (unixepoch()),
  started_at INTEGER, completed_at INTEGER, cancelled_at INTEGER,
  cancelled_by TEXT CHECK (cancelled_by IN ('customer','admin')),
  CHECK (slot_start < slot_end),
  CHECK (status NOT IN ('washing','completed') OR started_at IS NOT NULL),
  CHECK (status <> 'completed' OR (completed_at IS NOT NULL AND completed_at >= started_at)),
  CHECK (status <> 'cancelled' OR (cancelled_at IS NOT NULL AND cancelled_by IS NOT NULL))
) STRICT;
CREATE UNIQUE INDEX lane_one_car ON wash_jobs(status) WHERE status = 'washing';
CREATE INDEX lane_live ON wash_jobs(slot_start, slot_end) WHERE status IN ('waiting','washing');
CREATE INDEX wash_jobs_user ON wash_jobs(user_id, created_at DESC);
CREATE INDEX wash_jobs_vehicle ON wash_jobs(vehicle_id, created_at DESC);
CREATE INDEX wash_jobs_done ON wash_jobs(status, completed_at);

CREATE TRIGGER lane_overlap_insert BEFORE INSERT ON wash_jobs
WHEN NEW.status IN ('waiting','washing') AND EXISTS (
  SELECT 1 FROM wash_jobs WHERE status IN ('waiting','washing')
    AND slot_start < NEW.slot_end AND slot_end > NEW.slot_start)
BEGIN SELECT RAISE(ABORT,'SLOT_TAKEN'); END;

CREATE TRIGGER lane_overlap_move BEFORE UPDATE OF slot_start, slot_end ON wash_jobs
WHEN NEW.status IN ('waiting','washing') AND EXISTS (
  SELECT 1 FROM wash_jobs WHERE id <> NEW.id AND status IN ('waiting','washing')
    AND slot_start < NEW.slot_end AND slot_end > NEW.slot_start)
BEGIN SELECT RAISE(ABORT,'SLOT_TAKEN'); END;

CREATE TRIGGER wash_starts_waiting BEFORE INSERT ON wash_jobs
WHEN NEW.status <> 'waiting' BEGIN SELECT RAISE(ABORT,'BAD_TRANSITION'); END;

-- washing -> waiting exists only so the manager can undo a mistaken start.
CREATE TRIGGER wash_transition BEFORE UPDATE OF status ON wash_jobs
WHEN OLD.status <> NEW.status AND NOT (
  (OLD.status = 'waiting' AND NEW.status IN ('washing','cancelled')) OR
  (OLD.status = 'washing' AND NEW.status IN ('completed','waiting')))
BEGIN SELECT RAISE(ABORT,'BAD_TRANSITION'); END;

CREATE TABLE wash_job_services (
  job_id TEXT NOT NULL REFERENCES wash_jobs(id) ON DELETE CASCADE,
  service_id TEXT NOT NULL REFERENCES services(id),
  price INTEGER NOT NULL CHECK (price >= 0),
  duration_min INTEGER NOT NULL CHECK (duration_min > 0),
  PRIMARY KEY (job_id, service_id)
) STRICT, WITHOUT ROWID;

CREATE TABLE wash_job_photos (
  job_id TEXT NOT NULL REFERENCES wash_jobs(id) ON DELETE CASCADE,
  media_id TEXT NOT NULL REFERENCES media(id),
  PRIMARY KEY (job_id, media_id)
) STRICT, WITHOUT ROWID;

CREATE TABLE reviews (
  job_id TEXT PRIMARY KEY REFERENCES wash_jobs(id),
  user_id TEXT NOT NULL REFERENCES users(id),
  stars INTEGER NOT NULL CHECK (stars BETWEEN 1 AND 5),
  comment TEXT CHECK (comment IS NULL OR length(comment) <= 1000),
  created_at INTEGER NOT NULL DEFAULT (unixepoch())
) STRICT;
CREATE TRIGGER review_needs_own_completed_wash BEFORE INSERT ON reviews
WHEN NOT EXISTS (SELECT 1 FROM wash_jobs WHERE id = NEW.job_id AND user_id = NEW.user_id AND status = 'completed')
BEGIN SELECT RAISE(ABORT,'WASH_NOT_COMPLETED'); END;
