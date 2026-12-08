import getpass
from urllib.parse import quote_plus

import folium
import pandas as pd
from sqlalchemy import create_engine, text

HUB = "KUL"   # change this to any airport code, e.g. "SIN" or "SYD"

password = quote_plus(getpass.getpass("Postgres password: "))
engine = create_engine(
    f"postgresql+psycopg2://postgres:{password}@localhost:5432/airline_routes"
)

hub = pd.read_sql(
    text("SELECT name, latitude, longitude FROM airports WHERE iata = :h"),
    engine, params={"h": HUB},
).iloc[0]

dests = pd.read_sql(
    text("""
        SELECT DISTINCT da.iata, da.city, da.country, da.latitude, da.longitude
        FROM routes r
        JOIN airports sa ON sa.airport_id = r.src_airport_id
        JOIN airports da ON da.airport_id = r.dst_airport_id
        WHERE sa.iata = :h
    """),
    engine, params={"h": HUB},
)
print(f"{HUB} has {len(dests)} distinct destinations")

m = folium.Map(
    location=[hub.latitude, hub.longitude],
    zoom_start=3,
    tiles="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}",
    attr="Tiles &copy; Esri",
)

for d in dests.itertuples():
    folium.PolyLine(
        [(hub.latitude, hub.longitude), (d.latitude, d.longitude)],
        weight=1, opacity=0.5,
    ).add_to(m)
    folium.CircleMarker(
        (d.latitude, d.longitude), radius=3,
        tooltip=f"{d.iata}: {d.city}, {d.country}",
    ).add_to(m)

folium.Marker((hub.latitude, hub.longitude), tooltip=hub["name"],
              icon=folium.Icon(color="red")).add_to(m)

m.save(f"{HUB}_routes.html")
print(f"Saved {HUB}_routes.html")