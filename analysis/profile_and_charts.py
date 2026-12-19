"""
Profile the raw crop dataset and generate the charts used in the README.

It mirrors the cleaning rules in sql/05_clean_view.sql so the numbers can be
cross-checked against what Snowflake returns.

Run from the repo root:
    pip install -r requirements.txt
    python analysis/profile_and_charts.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
IMG = ROOT / "images"
IMG.mkdir(exist_ok=True)

# ---------- load + clean (same rules as the SQL view) ----------
df = pd.read_csv(ROOT / "data" / "data_season.csv")
df = df.rename(columns={
    "Year": "year", "Location": "location", "Area": "area",
    "Rainfall": "rainfall_mm", "Temperature": "temperature",
    "Soil type": "soil_type", "Irrigation": "irrigation",
    "yeilds": "yield_qty", "Humidity": "humidity_pct",
    "Crops": "crop", "price": "price_raw", "Season": "season",
})
df["crop"] = df["crop"].str.strip().replace({"Cardamum": "Cardamom"})
df["soil_type"] = (
    df["soil_type"].str.strip().str.capitalize().fillna("Unknown")
)  # 'Sandy loam ' -> 'Sandy loam', 'Red ' -> 'Red'
df["temp_valid"] = df["temperature"].between(10, 50)
df["temperature_c"] = df["temperature"].where(df["temp_valid"])
df["rain_suspect"] = df["rainfall_mm"] < 500
df["yield_per_area"] = df["yield_qty"] / df["area"]

# ---------- numbers for the README ----------
print("rows:", len(df))
print("invalid temperature rows:", (~df.temp_valid).sum(),
      f"({(~df.temp_valid).mean():.1%})")
print("suspect rainfall rows:", df.rain_suspect.sum(),
      f"({df.rain_suspect.mean():.1%})")
print("missing soil type (raw):", (df.soil_type == "Unknown").sum())
tot = df.yield_qty.sum()
print("total yield:", round(tot))
for col in ["crop", "location", "season", "year"]:
    t = df.groupby(col).yield_qty.sum().sort_values(ascending=False)
    print(f"\n-- total yield by {col} (share %) --")
    print((t / tot * 100).round(1).to_string())
print("\nrecords per year:\n", df.groupby("year").size().to_string())

# ---------- charts ----------
plt.rcParams.update({"figure.dpi": 130, "axes.spines.top": False,
                     "axes.spines.right": False, "font.size": 10})
BLUE, GREY, RED = "#2563eb", "#9ca3af", "#dc2626"

# 1. total yield by crop
t = df.groupby("crop").yield_qty.sum().sort_values()
fig, ax = plt.subplots(figsize=(8, 5))
ax.barh(t.index, t.values / 1e6, color=BLUE)
ax.set_xlabel("Total yield (millions, source units not specified)")
ax.set_title("Total yield by crop")
fig.tight_layout(); fig.savefig(IMG / "01_yield_by_crop.png"); plt.close(fig)

# 2. total yield by location
t = df.groupby("location").yield_qty.sum().sort_values()
fig, ax = plt.subplots(figsize=(8, 5))
ax.barh(t.index, t.values / 1e6, color=BLUE)
ax.set_xlabel("Total yield (millions)")
ax.set_title("Total yield by location")
fig.tight_layout(); fig.savefig(IMG / "02_yield_by_location.png"); plt.close(fig)

# 3. yield by season
t = df.groupby("season").yield_qty.sum()
fig, ax = plt.subplots(figsize=(6, 4))
ax.bar(t.index, t.values / 1e6, color=BLUE)
ax.set_ylabel("Total yield (millions)")
ax.set_title("Total yield by season")
fig.tight_layout(); fig.savefig(IMG / "03_yield_by_season.png"); plt.close(fig)

# 4. yearly trend + records per year (shows uneven coverage)
g = df.groupby("year").agg(total=("yield_qty", "sum"), n=("year", "size"))
fig, (a1, a2) = plt.subplots(2, 1, figsize=(8, 6), sharex=True)
a1.plot(g.index, g.total / 1e6, marker="o", color=BLUE)
a1.set_ylabel("Total yield (millions)")
a1.set_title("Yearly total yield vs. number of records")
a2.bar(g.index, g.n, color=GREY)
a2.set_ylabel("Records in dataset")
fig.tight_layout(); fig.savefig(IMG / "04_yearly_trend.png"); plt.close(fig)

# 5. data-quality issues found
raw_soil = pd.read_csv(ROOT / "data" / "data_season.csv")["Soil type"]
issues = {
    "Temperature outside 10-50 C": int((~df.temp_valid).sum()),
    "Rainfall below 500 mm (suspect)": int(df.rain_suspect.sum()),
    "Soil type missing": int((df.soil_type == "Unknown").sum()),
    "Soil label had stray spaces": int(
        (raw_soil.dropna() != raw_soil.dropna().str.strip()).sum()),
}
s = pd.Series(issues).sort_values()
fig, ax = plt.subplots(figsize=(8, 3.5))
ax.barh(s.index, s.values, color=RED)
ax.set_xlabel(f"Rows affected (out of {len(df):,})")
ax.set_title("Data-quality issues found in the raw file")
fig.tight_layout(); fig.savefig(IMG / "05_data_quality.png"); plt.close(fig)
print("\ncharts saved to", IMG)
