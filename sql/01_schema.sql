CREATE TABLE airlines (
  airline_id INT PRIMARY KEY,
  name TEXT NOT NULL,
  alias TEXT,
  iata TEXT,
  icao TEXT,
  callsign TEXT,
  country TEXT,
  active TEXT
);

CREATE TABLE airports (
  airport_id INT PRIMARY KEY,
  name TEXT NOT NULL,
  city TEXT,
  country TEXT,
  iata TEXT,
  icao TEXT,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  altitude_ft INT,
  tz_offset NUMERIC,
  dst TEXT,
  tz_name TEXT,
  type TEXT,
  source TEXT
);

-- Raw copy of the routes file, loaded exactly as-is
CREATE TABLE routes_raw (
  airline_code TEXT,
  airline_id INT,
  src_code TEXT,
  src_airport_id INT,
  dst_code TEXT,
  dst_airport_id INT,
  codeshare TEXT,
  stops INT,
  equipment TEXT
);

-- Clean routes table (filled by 03_clean.sql)
CREATE TABLE routes (
  route_id SERIAL PRIMARY KEY,
  airline_id INT NOT NULL REFERENCES airlines(airline_id),
  src_airport_id INT NOT NULL REFERENCES airports(airport_id),
  dst_airport_id INT NOT NULL REFERENCES airports(airport_id),
  codeshare BOOLEAN NOT NULL DEFAULT FALSE,
  stops INT NOT NULL DEFAULT 0,
  equipment TEXT
);