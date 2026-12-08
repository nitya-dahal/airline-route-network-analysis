import getpass
from urllib.parse import quote_plus

import networkx as nx
import pandas as pd
from sqlalchemy import create_engine

password = quote_plus(getpass.getpass("Postgres password: "))
engine = create_engine(
    f"postgresql+psycopg2://postgres:{password}@localhost:5432/airline_routes"
)

# One row per airport pair where BOTH ends are in Asia-Pacific
query = """
SELECT DISTINCT src_iata, dst_iata
FROM route_details
WHERE src_region IS NOT NULL AND dst_region IS NOT NULL
  AND src_iata IS NOT NULL AND dst_iata IS NOT NULL
  AND src_iata <> dst_iata;
"""
edges = pd.read_sql(query, engine)
print("Airport pairs:", len(edges))

G = nx.Graph()
G.add_edges_from(edges.itertuples(index=False, name=None))
print("Airports:", G.number_of_nodes(), "Connections:", G.number_of_edges())

degree = dict(G.degree())
betweenness = nx.betweenness_centrality(G)  # may take up to a minute

df = pd.DataFrame({
    "airport": list(G.nodes()),
    "connections": [degree[n] for n in G.nodes()],
    "betweenness": [betweenness[n] for n in G.nodes()],
})
df["degree_rank"] = df["connections"].rank(ascending=False, method="min").astype(int)
df["betweenness_rank"] = df["betweenness"].rank(ascending=False, method="min").astype(int)
df = df.sort_values("betweenness", ascending=False)

print(df.head(15).to_string(index=False))
df.to_csv("airport_centrality.csv", index=False)
print("Saved airport_centrality.csv")