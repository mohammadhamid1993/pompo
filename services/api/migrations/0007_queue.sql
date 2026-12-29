-- arrived_at: the car is at the station, confirmed by the manager. Someone who is here is never "late".
ALTER TABLE wash_jobs ADD COLUMN arrived_at INTEGER;
ALTER TABLE wash_jobs ADD COLUMN late_moves INTEGER NOT NULL DEFAULT 0 CHECK (late_moves >= 0);
-- no_show: the queue gave up on a car that never came. cancelled_by is then 'admin', the station's side.
ALTER TABLE wash_jobs ADD COLUMN cancel_reason TEXT CHECK (cancel_reason IN ('no_show'));

-- Only a wash earns a loyalty stamp, and only a wash can be the free one. Polishing is neither.
ALTER TABLE services ADD COLUMN is_wash INTEGER NOT NULL DEFAULT 1 CHECK (is_wash IN (0,1));
UPDATE services SET is_wash = 0 WHERE id IN ('interior_detail','body_polish');
