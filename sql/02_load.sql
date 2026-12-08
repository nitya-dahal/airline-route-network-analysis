\copy airlines   FROM 'data/airlines.dat.csv'  WITH (FORMAT csv, NULL '\N', ENCODING 'UTF8');
\copy airports   FROM 'data/airports.dat.csv'  WITH (FORMAT csv, NULL '\N', ENCODING 'UTF8');
\copy routes_raw FROM 'data/routes.dat.csv'    WITH (FORMAT csv, NULL '\N', ENCODING 'UTF8');