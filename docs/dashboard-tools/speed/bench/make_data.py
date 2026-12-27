"""Write the made-up benchmark data: 13 months of daily counts. Same shape as mart_kpi_daily, invented numbers.

    python make_data.py
"""
import csv
import math
from datetime import date, timedelta
from pathlib import Path

OUT = Path(__file__).parent / "data"
OUT.mkdir(exist_ok=True)
with open(OUT / "daily.csv", "w", newline="") as f:
    out = csv.writer(f, lineterminator="\n")
    out.writerow(["event_date", "month", "dau", "wau", "mau"])
    for i in range(395):
        day = date(2025, 6, 1) + timedelta(days=i)
        wave = math.sin(i / 40) * 0.04
        weekend = 0.72 if day.weekday() >= 5 else 1
        out.writerow([day, f"{day:%Y-%m}", round(640_000 * (1 + wave) * weekend),
                      round(2_600_000 * (1 + wave)), round(6_100_000 * (1 + wave))])
