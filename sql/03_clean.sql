-- Good rows go into routes
INSERT INTO routes (airline_id, src_airport_id, dst_airport_id, codeshare, stops, equipment)
SELECT r.airline_id, r.src_airport_id, r.dst_airport_id,
       (r.codeshare = 'Y'), COALESCE(r.stops, 0), r.equipment
FROM routes_raw r
JOIN airlines a ON a.airline_id = r.airline_id
JOIN airports s ON s.airport_id = r.src_airport_id
JOIN airports d ON d.airport_id = r.dst_airport_id;

-- Bad rows are kept aside instead of being thrown away
CREATE TABLE routes_rejected AS
SELECT r.*
FROM routes_raw r
LEFT JOIN airlines a ON a.airline_id = r.airline_id
LEFT JOIN airports s ON s.airport_id = r.src_airport_id
LEFT JOIN airports d ON d.airport_id = r.dst_airport_id
WHERE a.airline_id IS NULL OR s.airport_id IS NULL OR d.airport_id IS NULL;