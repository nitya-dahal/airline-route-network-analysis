# Airline Route Network Analysis: Asia-Pacific

A PostgreSQL + Python project that models global airline routes and analyses the Asia-Pacific network: which airports are the biggest hubs, which are the key connectors, and how much traffic is domestic versus international.

**Tools:** PostgreSQL, Python (pandas, SQLAlchemy, matplotlib, networkx, folium)

## Questions answered
1. Which Asia-Pacific airports are the busiest hubs, overall and per country?
2. How much of the region's route network is domestic, regional or international?
3. Which airports act as the key connectors in the network?
4. Which airlines dominate Kuala Lumpur (KUL)?

## Data
Public [OpenFlights](https://openflights.org/data) files: airlines (6,162 rows), airports (7,698 rows) and routes (67,663 rows). Data © OpenFlights, used under the Open Database License (ODbL).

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

<p align="center">
  <img src="https://github.com/user-attachments/assets/5bbcb840-723c-4452-916f-9f671eac8a9d" alt="Top 15 Asia-Pacific hubs by distinct destinations" width="600">
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/8803b37b-3f3a-4c1c-9f3a-be1eadb7ab78" alt="Routes from Kuala Lumpur (KUL)" width="700">
</p>

<p align="center"><em>All destinations served from KUL in the dataset</em></p>

**Domestic vs international.** 64.2% of routes are domestic, 17.1% stay within the same sub-region, 10.7% go to another Asia-Pacific region and 7.9% leave the region.

**Key connectors (network analysis).** Using betweenness centrality on a graph of Asia-Pacific airports:
- Sydney ranks 1st as a connector despite ranking 15th by number of connections. Brisbane, Auckland, Papeete, Port Moresby and Port Vila also rank far higher than their size suggests. They are the gateways linking Pacific islands to the rest of the network.
- Large Chinese hubs rank much lower as connectors than as hubs (Shanghai Pudong: 3rd by connections, 18th by betweenness), because their size comes from dense domestic networks.
- **KUL is 4th as a connector**, ahead of Hong Kong and Beijing, though only 7th by connections.

**Data quality.** The dataset's `codeshare` flag is unreliable. At KUL, American Airlines appears with 8 records flagged as non-codeshare, all to destinations also served by Malaysia Airlines (Bangkok, Paris, Frankfurt, Langkawi, London, Tokyo, Penang, Singapore), which looks like partner-sold seats. Because route records can overcount a hub's service, I use distinct destinations as the main connectivity measure.

**Performance.** A KUL route lookup took 9.7 ms with sequential scans. Indexing `routes(src_airport_id)` cut it to 3.8 ms, and adding an index on `airports(iata)` brought it to 1.1 ms (about 9x faster overall, verified with `EXPLAIN ANALYZE`). The table is small (66k rows), so the absolute gains are small, but the query plans changed from Seq Scan to Index Scan as expected.

## How to run it
1. Create a PostgreSQL database called `airline_routes`.
2. From the project folder in `psql`, run `sql/01_schema.sql` to `sql/06_indexes.sql` in order, using `\i sql/01_schema.sql` and so on. On Windows, run `\encoding UTF8` first.
3. Run `pip install -r requirements.txt`, then run the scripts from inside `python/`. Each one asks for your database password.

## Project Structure

| Where | What's inside |
|---|---|
| `data/` | The three raw OpenFlights CSV files |
| `sql/` | Numbered files that build the database: `01` tables, `02` load data, `03` clean routes, `04` region lookup, `05` view, `06` indexes. `07_analysis.sql` has all the queries |
| `python/` | Three scripts (hub chart, network analysis, KUL map) and what they produce |
| `requirements.txt` | Python packages needed to run the scripts |

