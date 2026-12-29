-- Which campaign a notification came from, so the manager sees how many people got it and read it.
ALTER TABLE notifications ADD COLUMN campaign_id TEXT REFERENCES campaigns(id);
CREATE INDEX notifications_campaign ON notifications(campaign_id) WHERE campaign_id IS NOT NULL;
CREATE INDEX campaigns_due ON campaigns(send_at) WHERE status = 'scheduled';
CREATE INDEX reviews_time ON reviews(created_at DESC);
CREATE INDEX wash_jobs_cancelled ON wash_jobs(cancelled_at) WHERE status = 'cancelled';
