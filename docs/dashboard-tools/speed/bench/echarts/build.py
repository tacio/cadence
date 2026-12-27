"""Build step: bake the rows into a JSON file, as a CI job would after querying the warehouse."""
import csv
import json
import shutil
from pathlib import Path

HERE = Path(__file__).parent
SITE = HERE / "site"
SITE.mkdir(exist_ok=True)
with open(HERE.parent / "data/daily.csv") as f:
    (SITE / "daily.json").write_text(json.dumps(list(csv.DictReader(f))))
shutil.copy(HERE / "index.html", SITE)
shutil.copy(HERE.parent / "node_modules/echarts/dist/echarts.min.js", SITE)
