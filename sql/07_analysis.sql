-- =====================================================
-- Airline Route Network Analysis: Asia-Pacific
-- Note: "routes" counts route records (airline x airport pair),
-- not flights or passengers.
-- =====================================================

-- Q1. Route records departing from each Asia-Pacific region
SELECT cr.region, COUNT(*) AS routes_departing
FROM routes r
JOIN airports a        ON a.airport_id = r.src_airport_id
JOIN country_region cr ON cr.country = a.country
GROUP BY cr.region
ORDER BY routes_departing DESC;

-- Q2. Top 10 departure airports by route records
SELECT a.iata, a.name, a.country, COUNT(*) AS routes_out
FROM routes r
JOIN airports a        ON a.airport_id = r.src_airport_id
JOIN country_region cr ON cr.country = a.country
GROUP BY a.iata, a.name, a.country
ORDER BY routes_out DESC
LIMIT 10;

-- Q3. Busiest hub in each country (CTE + window function)
WITH hub_counts AS (
  SELECT a.iata, a.name, a.country, COUNT(*) AS routes_out
  FROM routes r
  JOIN airports a        ON a.airport_id = r.src_airport_id
  JOIN country_region cr ON cr.country = a.country
  GROUP BY a.iata, a.name, a.country
),
ranked AS (
  SELECT *, RANK() OVER (PARTITION BY country ORDER BY routes_out DESC) AS country_rank
  FROM hub_counts
)
SELECT country, iata, name, routes_out
FROM ranked
WHERE country_rank = 1
ORDER BY routes_out DESC;

-- Q4. Route records vs distinct destinations (better connectivity measure)
SELECT a.iata, a.country,
       COUNT(*) AS route_records,
       COUNT(DISTINCT r.dst_airport_id) AS distinct_destinations
FROM routes r
JOIN airports a        ON a.airport_id = r.src_airport_id
JOIN country_region cr ON cr.country = a.country
GROUP BY a.iata, a.country
ORDER BY distinct_destinations DESC
LIMIT 10;

-- Q5. Domestic vs regional vs international routes (multi-step CTE)
WITH route_geo AS (
  SELECT sa.country AS src_country, da.country AS dst_country,
         scr.region AS src_region, dcr.region AS dst_region
  FROM routes r
  JOIN airports sa         ON sa.airport_id = r.src_airport_id
  JOIN airports da         ON da.airport_id = r.dst_airport_id
  JOIN country_region scr  ON scr.country = sa.country
  LEFT JOIN country_region dcr ON dcr.country = da.country
),
classified AS (
  SELECT CASE
           WHEN src_country = dst_country THEN '1. Domestic'
           WHEN dst_region = src_region   THEN '2. Same sub-region'
           WHEN dst_region IS NOT NULL    THEN '3. Other Asia-Pacific'
           ELSE                                '4. Outside Asia-Pacific'
         END AS route_type
  FROM route_geo
)
SELECT route_type, COUNT(*) AS routes,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM classified
GROUP BY route_type
ORDER BY route_type;

-- Q6. Airlines with the most route records out of KUL (uses the view)
SELECT airline, COUNT(*) AS routes_from_kul
FROM route_details
WHERE src_iata = 'KUL'
GROUP BY airline
ORDER BY routes_from_kul DESC
LIMIT 10;

-- Q7. Data-quality check: is the dataset's codeshare flag reliable?
SELECT airline, codeshare, COUNT(*) AS routes
FROM route_details
WHERE src_iata = 'KUL'
  AND airline IN ('American Airlines', 'Malaysia Airlines', 'AirAsia')
GROUP BY airline, codeshare
ORDER BY airline, codeshare;

-- Q8. Do American Airlines' KUL records match Malaysia Airlines' routes?
SELECT dst_iata,
       COUNT(*) FILTER (WHERE airline = 'American Airlines') AS american,
       COUNT(*) FILTER (WHERE airline = 'Malaysia Airlines') AS malaysia
FROM route_details
WHERE src_iata = 'KUL'
GROUP BY dst_iata
HAVING COUNT(*) FILTER (WHERE airline = 'American Airlines') > 0;