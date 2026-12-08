# Airline Route Network Analysis: Asia-Pacific

A PostgreSQL + Python project that models global airline routes and analyses the Asia-Pacific network: which airports are the biggest hubs, which are the key connectors, and how much traffic is domestic versus international.

**Tools:** PostgreSQL 18, Python 3.12 (pandas, SQLAlchemy, matplotlib, networkx, folium)

## Questions answered
1. Which Asia-Pacific airports are the busiest hubs, overall and per country?
2. How much of the region's route network is domestic, regional or international?
3. Which airports act as the key connectors in the network?
4. Which airlines dominate Kuala Lumpur (KUL)?

## Data
Public [OpenFlights](https://openflights.org/data.html) files: airlines (6,162 rows), airports (7,698 rows) and routes (67,663 rows). Please credit OpenFlights and check their licence terms if you reuse the data. The route data is a historical snapshot rather than current schedules, so findings describe that network, not today's.

**Important:** a "route" here is one record of an airline flying between two airports. It is not a count of flights or passengers.

## Database design
| Table | Purpose |
|---|---|
| `airlines`, `airports` | Reference data, loaded directly |
| `routes_raw` | Routes file loaded exactly as-is |
| `routes` | Clean routes with foreign keys to airlines and airports (66,316 rows) |
| `routes_rejected` | 1,347 rows with missing or unknown airline/airport IDs, kept for inspection |
| `country_region` | My own lookup mapping 48 countries to East Asia, Southeast Asia, South Asia or Oceania |
| `route_details` (view) | Routes joined to airline, airport and region names |

The Middle East and Central Asia are deliberately excluded from the Asia-Pacific scope.

## Findings

**Region size.** East Asia accounts for about 10,900 of the 18,200 route records departing the region, mostly China.

**Hubs.** Beijing (PEK) leads with about 200 distinct destinations, followed by Shanghai Pudong, Guangzhou, Hong Kong, Incheon and Singapore. KUL is 7th to 8th, depending on how destinations are counted, and has the most routes of any Malaysian airport in this data.

![Top hubs](python/top_hubs.png)

![KUL route map](python/kul_routes.png)

**Domestic vs international.** 64.2% of routes are domestic, 17.1% stay within the same sub-region, 10.7% go to another Asia-Pacific region and 7.9% leave the region.

**Key connectors (network analysis).** Using betweenness centrality on a graph of Asia-Pacific airports:
- Sydney ranks 1st as a connector despite ranking 15th by number of connections. Brisbane, Auckland, Papeete, Port Moresby and Port Vila also rank far higher than their size suggests. They are the gateways linking Pacific islands to the rest of the network.
- Large Chinese hubs rank much lower as connectors than as hubs (Shanghai Pudong: 3rd by connections, 18th by betweenness), because their size comes from dense domestic networks.
- **KUL is 4th as a connector**, ahead of Hong Kong and Beijing, though only 7th by connections.

**Data quality.** The dataset's `codeshare` flag is unreliable. At KUL, American Airlines appears with 8 records flagged as non-codeshare, all to destinations also served by Malaysia Airlines (Bangkok, Paris, Frankfurt, Langkawi, London, Tokyo, Penang, Singapore), which looks like partner-sold seats. Because route records can overcount a hub's service, I use distinct destinations as the main connectivity measure.

**Performance.** A KUL route lookup took 9.7 ms with sequential scans. Indexing `routes(src_airport_id)` cut it to 3.8 ms, and adding an index on `airports(iata)` brought it to 1.1 ms (about 9x faster overall, verified with `EXPLAIN ANALYZE`). The table is small (66k rows), so the absolute gains are small, but the query plans changed from Seq Scan to Index Scan as expected.

## Limitations
- Route records are not flights or passengers.
- The data is an older snapshot.
- Betweenness is calculated on an unweighted graph where both ends of a route are inside my Asia-Pacific scope. Links to the Middle East, Europe and the Americas are excluded, and sparse island regions like Oceania score high partly because of how few gateway airports connect them.
- The `codeshare` flag is unreliable, as described above.

## How to run it
1. Install PostgreSQL and create a database: `CREATE DATABASE airline_routes;`
2. From the project folder in `psql`, run the SQL files in order:
   ```
   \i sql/01_schema.sql
   \i sql/02_load.sql
   \i sql/03_clean.sql
   \i sql/04_regions.sql
   \i sql/05_views.sql
   \i sql/06_indexes.sql
   ```
   On Windows, run `\encoding UTF8` in `psql` before loading so accented airport names are read correctly.

   `sql/07_analysis.sql` contains all the analysis queries.
3. Install the Python packages: `pip install -r requirements.txt`
4. Run the scripts from inside the `python/` folder, because they save their output files into the folder they run from: `01_top_hubs.py` (chart), `02_network.py` (centrality CSV) and `03_route_map.py` (interactive map). Each asks for your PostgreSQL password.

## Project structure
```
airline-route-analysis/
├── data/      raw OpenFlights CSV files
├── sql/       schema, load, clean, regions, views, indexes, analysis
├── python/    charts, network analysis, route map and their outputs
├── README.md
└── requirements.txt
```
