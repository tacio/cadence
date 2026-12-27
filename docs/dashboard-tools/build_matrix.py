"""Turn facts and scores into the decision matrix.

Reads facts/*.yml, speed/facts/*.yml, scores/*.yml, speed/bench/*/result*.json, repo_metrics.csv, weights.csv, adjustments.csv.
Writes matrix.csv, sensitivity.csv and the generated tables in README.md. Needs PyYAML.

    python docs/dashboard-tools/build_matrix.py
"""
import copy
import csv
import json
import random
import re
from datetime import date
from pathlib import Path

import yaml

HERE = Path(__file__).parent
MEASURED_ON = date(2026, 12, 27)
CASES = ("portfolio", "company")
POINTS = ("public_and_private", "roles_or_groups", "row_level", "per_user_filters")
# Share of data engineer postings (n = 6,877, InterviewStack.io, May 2026). Others were not named there.
POSTING_SHARE = {"power-bi": 14, "tableau": 11, "looker": 9}
# Source is on GitHub but the license is commercial, so the rules for closed products apply.
CLOSED = {"anychart"}
DRAWS = 5000


def rows(name):
    with open(HERE / name, newline="") as f:
        return list(csv.DictReader(f))


def at_least(value, steps):
    """Score for "higher is better" steps, listed from the score 5 threshold down."""
    return next((5 - i for i, step in enumerate(steps) if value >= step), 1)


def at_most(value, steps):
    """Score for "lower is better" steps. No price means quote only, which scores 1."""
    return 1 if value is None else next((5 - i for i, step in enumerate(steps) if value <= step), 1)


def set_field(facts, path, value):
    *parents, last = path.split(".")
    for key in parents:
        facts = facts[key]
    if last not in facts:
        raise KeyError(path)
    facts[last] = value


def parse(text):
    return None if text == "null" else yaml.safe_load(text)


def maturity(slug, facts, repo):
    year, month = re.match(r"(\d{4})(?:-(\d{2}))?", str(facts["first_public_release"])).groups()
    age = (MEASURED_ON - date(int(year), int(month or 1), 1)).days / 365.25
    if repo and slug not in CLOSED:
        activity = at_least(int(repo["commits_90d"]), (200, 50, 10, 1))
        adoption = at_least(int(repo["stars"]), (20000, 5000, 1000, 200))
    else:
        released = date.fromisoformat(str(facts["latest_release"]["date"]))
        days = (MEASURED_ON - released).days
        activity = 5 if days <= 90 else 3 if days <= 180 else 1
        share = POSTING_SHARE.get(slug)
        adoption = 2 if share is None else 5 if share >= 5 else 4 if share >= 1 else 3
    return round((at_least(age, (8, 5, 3, 1)) + activity + adoption) / 3, 2)


def first_load(f):
    return max(1, 5 - f["heavy_page"] - f["queries_warehouse"] - f["cold_start"] - 2 * f["browser_runtime"])


def filter_response(f):
    silent = f["class"] < 5 and not f["shows_progress"]
    return max(1, f["class"] - silent)


def ready_made(parts):
    values = [v for k, v in parts.items() if k != "note"]
    return sum(values) / len(values)


def measured(slug, facts, repo, case):
    edition = facts[f"{case}_case"]
    speed = facts["speed"][f"{case}_case"]
    price_steps = (0, 10, 50, 300) if case == "portfolio" else (100, 500, 1200, 3000)
    agent = facts["agent_support"]
    return {
        "charts": at_least(sum(v["built_in"] is True for v in facts["visuals"].values()), (5, 4, 3, 2)),
        "price": at_most(edition["usd_per_month"], price_steps),
        "services": max(1, 5 - speed["services"]),
        "first_load": first_load(speed["first_load"]),
        "filter_response": filter_response(speed["filter_response"]),
        "build_effort": round(1 + 4 * ready_made(speed["parts"]), 2),
        "permissions": 1 + sum(edition["permissions"][p] for p in POINTS),
        "agent_support": {3: 5, 2: 4, 1: 3, 0: 1}[
            sum(agent[k] is True for k in ("mcp_server", "agent_skill", "llm_docs"))],
        "maturity": maturity(slug, facts, repo),
        "public_link": {"yes_no_limits": 5, "yes_with_limits": 4, "no": 1}[facts["portfolio_case"]["public_link"]],
    }


def total(scores, weights):
    return sum(scores[c] * w for c, w in weights.items()) / sum(weights.values())


def ranking(table, weights):
    return sorted(table, key=lambda slug: -total(table[slug], weights))


def markdown(header, body):
    lines = ["| " + " | ".join(header) + " |", "|" + " --- |" * len(header)]
    return "\n".join(lines + ["| " + " | ".join(str(c) for c in row) + " |" for row in body])


def fill(text, name, content):
    pattern = rf"(<!-- {name}:start -->).*?(<!-- {name}:end -->)"
    text, count = re.subn(pattern, lambda m: f"{m[1]}\n{content}\n{m[2]}", text, flags=re.S)
    if count != 1:
        raise ValueError(f"README needs one {name} block, found {count}")
    return text


def money(value):
    return "quote / not published" if value is None else f"${value:,.0f}"


def main():
    tools = {r["slug"]: r for r in rows("contenders.csv")}
    repos = {r["tool"]: r for r in rows("repo_metrics.csv")}
    weight_rows = rows("weights.csv")
    order = [r["criterion"] for r in weight_rows]
    group = {r["criterion"]: r["group"] for r in weight_rows}
    weights = {c: {r["criterion"]: float(r[c]) for r in weight_rows} for c in CASES}
    judged_ids = [r["criterion"] for r in weight_rows if r["type"] == "judged"]
    for case in CASES:
        assert abs(sum(weights[case].values()) - 100) < 1e-9

    raw = {s: yaml.safe_load((HERE / f"facts/{s}.yml").read_text()) for s in tools}
    for slug in tools:
        raw[slug]["speed"] = yaml.safe_load((HERE / f"speed/facts/{slug}.yml").read_text())
        for case, count in (("portfolio", 5), ("company", 7)):
            parts = raw[slug]["speed"][f"{case}_case"]["parts"]
            assert len([k for k in parts if k != "note"]) == count, (slug, case)
    for a in rows("adjustments.csv"):
        set_field(raw[a["slug"]], a["field"], a["used"] if a["field"] == "first_public_release" or
                  a["used"] == "no" else parse(a["used"]))
    best = copy.deepcopy(raw)
    for o in rows("open_points.csv"):
        set_field(best[o["slug"]], o["field"], parse(o["best_case"]))

    judged = {}
    for slug in tools:
        scores = yaml.safe_load((HERE / f"scores/{slug}.yml").read_text())["scores"]
        assert set(scores) == set(judged_ids), slug
        assert all(v["score"] in range(1, 6) for v in scores.values()), slug
        judged[slug] = {k: v["score"] for k, v in scores.items()}

    def build(facts, case):
        return {s: {**measured(s, facts[s], repos.get(t["name"]), case), **judged[s]}
                for s, t in tools.items() if facts[s]["bigquery"]["pass"] is True}

    tables = {c: build(raw, c) for c in CASES}
    best_tables = {c: build(best, c) for c in CASES}
    ranks = {c: ranking(tables[c], weights[c]) for c in CASES}

    with open(HERE / "matrix.csv", "w", newline="") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(["case", "rank", "tool", "branch", "total"] + order)
        for case in CASES:
            for i, s in enumerate(ranks[case], 1):
                out.writerow([case, i, tools[s]["name"], tools[s]["branch"],
                              f"{total(tables[case][s], weights[case]):.2f}"] +
                             [f"{tables[case][s][c]:g}" for c in order])

    # Sensitivity: named weight changes, then random weights and judged scores.
    sens, blocks = [], {}
    for case in CASES:
        base, table = weights[case], tables[case]
        scenarios = {"Base weights": base, "All criteria equal": {c: 1 for c in order if base[c]}}
        for g in dict.fromkeys(group.values()):
            if any(base[c] for c in order if group[c] == g):
                scenarios[f"{g} x2"] = {c: w * (2 if group[c] == g else 1) for c, w in base.items()}
                scenarios[f"{g} removed"] = {c: w * (group[c] != g) for c, w in base.items()}
        scenarios["Measured criteria only"] = {c: w * (c not in judged_ids) for c, w in base.items()}
        scenarios["Judged criteria only"] = {c: w * (c in judged_ids) for c, w in base.items()}
        for name, w in scenarios.items():
            sens.append([case, name] + [tools[s]["name"] for s in ranking(table, w)[:5]])
        sens.append([case, "Open points go the tool's way"] +
                    [tools[s]["name"] for s in ranking(best_tables[case], base)[:5]])

        rng = random.Random(28)
        first, top5 = dict.fromkeys(table, 0), dict.fromkeys(table, 0)
        for _ in range(DRAWS):
            w = {c: v * rng.uniform(0.5, 1.5) for c, v in base.items()}
            noisy = {s: {c: min(5, max(1, v + rng.choice((-1, 0, 0, 1)))) if c in judged_ids else v
                         for c, v in row.items()} for s, row in table.items()}
            order5 = ranking(noisy, w)[:5]
            first[order5[0]] += 1
            for s in order5:
                top5[s] += 1
        lead = sorted(table, key=lambda s: (-top5[s], -first[s]))[:10]
        blocks[f"random_{case}"] = markdown(
            ["Tool", "First", "In the top five"],
            [[tools[s]["name"], f"{first[s] / DRAWS:.0%}", f"{top5[s] / DRAWS:.0%}"] for s in lead])
    with open(HERE / "sensitivity.csv", "w", newline="") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(["case", "scenario", "first", "second", "third", "fourth", "fifth"])
        out.writerows(sens)

    groups = list(dict.fromkeys(group.values()))
    for case in CASES:
        used = [g for g in groups if any(weights[case][c] for c in order if group[c] == g)]
        body = []
        for i, s in enumerate(ranks[case], 1):
            row = tables[case][s]
            means = [f"{total(row, {c: weights[case][c] for c in order if group[c] == g}):.1f}" for g in used]
            body.append([i, tools[s]["name"], tools[s]["branch"], f"**{total(row, weights[case]):.2f}**"] + means)
        blocks[f"matrix_{case}"] = markdown(["#", "Tool", "Branch", "Total"] + used, body)

    mark = {1: "yes", 0.5: "own code", 0: "no"}
    blocks["permissions"] = markdown(
        ["Tool", "Edition for 5 authors + 50 viewers", "Price a month", "Public and private",
         "Roles decide who sees what", "Row-level security", "Different filters or parts per user"],
        [[tools[s]["name"], raw[s]["company_case"]["edition"].replace("|", "/"),
          money(raw[s]["company_case"]["usd_per_month"])] +
         [mark[raw[s]["company_case"]["permissions"][p]] for p in POINTS]
         for s in sorted(tables["company"], key=lambda s: -tables["company"][s]["permissions"])])

    bench = []
    for file in (HERE / "speed/bench").glob("*/result*.json"):
        row = tables["portfolio"][file.parent.name]
        r = json.loads(file.read_text())
        bench.append([r["tool"], f"{r['page_mb']} MB", f"{r['first_chart_s']} s", f"**{r['filter_s']} s**",
                      f"{row['first_load']:g}", f"{row['filter_response']:g}"])
    blocks["bench"] = markdown(
        ["Page", "Size", "First chart", "After a filter change", "First load score", "Filter score"],
        sorted(bench, key=lambda b: float(b[3].strip("* s"))))

    readme = HERE / "README.md"
    if readme.exists():
        text = readme.read_text()
        for name, content in blocks.items():
            text = fill(text, name, content)
        readme.write_text(text)
    return blocks


if __name__ == "__main__":
    for title, block in main().items():
        print(f"\n## {title}\n{block}")
