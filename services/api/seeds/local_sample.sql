-- SAMPLE prices and hours for a developer's local database only.
-- Never run this against the real one: the manager enters the real values.
INSERT OR REPLACE INTO service_prices
SELECT s.id, c.code,
  (CASE s.id WHEN 'exterior' THEN 15000 WHEN 'interior' THEN 15000 WHEN 'full' THEN 25000 WHEN 'engine' THEN 10000 WHEN 'interior_detail' THEN 60000 ELSE 120000 END)
  + (CASE c.code WHEN 'suv_small' THEN 5000 WHEN 'suv_large' THEN 10000 WHEN 'pickup' THEN 5000 WHEN 'van_bus' THEN 15000 ELSE 0 END),
  (CASE s.id WHEN 'exterior' THEN 25 WHEN 'interior' THEN 30 WHEN 'full' THEN 50 WHEN 'engine' THEN 20 WHEN 'interior_detail' THEN 120 ELSE 180 END)
FROM services s CROSS JOIN vehicle_classes c;
UPDATE working_hours SET is_open = 1, opens_min = 540, closes_min = 1200 WHERE weekday <> 5;
