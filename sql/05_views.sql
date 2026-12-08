-- Reusable view joining routes to airline, airport and region names.
CREATE VIEW route_details AS
SELECT r.route_id,
       al.name  AS airline,
       al.iata  AS airline_iata,
       r.codeshare,
       r.stops,
       sa.iata  AS src_iata,
       sa.name  AS src_airport,
       sa.city  AS src_city,
       sa.country AS src_country,
       scr.region AS src_region,
       da.iata  AS dst_iata,
       da.name  AS dst_airport,
       da.country AS dst_country,
       dcr.region AS dst_region
FROM routes r
JOIN airlines al ON al.airline_id = r.airline_id
JOIN airports sa ON sa.airport_id = r.src_airport_id
JOIN airports da ON da.airport_id = r.dst_airport_id
LEFT JOIN country_region scr ON scr.country = sa.country
LEFT JOIN country_region dcr ON dcr.country = da.country;