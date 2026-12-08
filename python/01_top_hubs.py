import getpass
from urllib.parse import quote_plus

import pandas as pd
import matplotlib.pyplot as plt
from sqlalchemy import create_engine

password = quote_plus(getpass.getpass("Postgres password: "))
engine = create_engine(
    f"postgresql+psycopg2://postgres:{password}@localhost:5432/airline_routes"
)

query = """
SELECT src_iata AS airport, src_country AS country,
       COUNT(DISTINCT dst_iata) AS destinations
FROM route_details
WHERE src_region IS NOT NULL AND src_iata IS NOT NULL
GROUP BY src_iata, src_country
ORDER BY destinations DESC
LIMIT 15;
"""

df = pd.read_sql(query, engine)
print(df)

fig, ax = plt.subplots(figsize=(8, 6))
ax.barh(df["airport"] + " (" + df["country"] + ")", df["destinations"])
ax.invert_yaxis()
ax.set_xlabel("Distinct destinations")
ax.set_title("Top 15 Asia-Pacific hubs by distinct destinations")
plt.tight_layout()
plt.savefig("top_hubs.png", dpi=150)
print("Saved top_hubs.png")