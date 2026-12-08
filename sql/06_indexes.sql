-- Indexes to speed up lookups and joins on the routes table.
-- IF NOT EXISTS means this file is safe to run more than once.

CREATE INDEX IF NOT EXISTS idx_routes_src       ON routes(src_airport_id);
CREATE INDEX IF NOT EXISTS idx_routes_dst       ON routes(dst_airport_id);
CREATE INDEX IF NOT EXISTS idx_routes_airline   ON routes(airline_id);
CREATE INDEX IF NOT EXISTS idx_airports_country ON airports(country);
CREATE INDEX IF NOT EXISTS idx_airports_iata    ON airports(iata);

ANALYZE;

-- To measure the effect, run before and after creating the indexes:
-- EXPLAIN ANALYZE
-- SELECT COUNT(*) FROM routes
-- WHERE src_airport_id = (SELECT airport_id FROM airports WHERE iata = 'KUL');