"""Measure repository activity for the open-source contenders.

Uses the GitHub search API through the `gh` CLI (read-only) and the PyPI and npm registries.
Writes repo_metrics.csv next to this file. Search allows about 30 calls a minute, hence the sleep.

    python docs/dashboard-tools/measure_repos.py
"""
import csv
import json
import subprocess
import time
import urllib.request
from datetime import date, timedelta
from pathlib import Path

HERE = Path(__file__).parent
TODAY = date.today()
SINCE = TODAY - timedelta(days=90)


def gh_search(kind, query):
    for attempt in range(4):
        time.sleep(2.2)
        run = subprocess.run(
            ["gh", "api", "-X", "GET", f"search/{kind}", "-f", f"q={query}", "-F", "per_page=1"],
            capture_output=True, text=True,
        )
        if run.returncode == 0:
            return json.loads(run.stdout)
        time.sleep(20)
    raise RuntimeError(run.stderr)


def get_json(url):
    with urllib.request.urlopen(url, timeout=30) as response:
        return json.load(response)


def latest_release(registry, package):
    """Newest stable version and its date."""
    if registry == "pypi":
        info = get_json(f"https://pypi.org/pypi/{package}/json")
        version = info["info"]["version"]
        return version, info["releases"][version][0]["upload_time"][:10]
    if registry == "npm":
        info = get_json(f"https://registry.npmjs.org/{package}")
        version = info["dist-tags"]["latest"]
        return version, info["time"][version][:10]
    return "", ""


def main():
    with open(HERE / "repos.csv") as f:
        repos = list(csv.DictReader(f))
    rows = []
    for r in repos:
        repo = gh_search("repositories", f"repo:{r['repo']}")["items"][0]
        commits = gh_search("commits", f"repo:{r['repo']} committer-date:>={SINCE}")["total_count"]
        version, released = latest_release(r["registry"], r["package"])
        rows.append({
            "tool": r["tool"], "repo": r["repo"], "measured_on": TODAY,
            "stars": repo["stargazers_count"], "created": repo["created_at"][:10],
            "commits_90d": commits, "license": (repo["license"] or {}).get("spdx_id", ""),
            "archived": repo["archived"], "latest_version": version, "released": released,
        })
        print(rows[-1])
    with open(HERE / "repo_metrics.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
