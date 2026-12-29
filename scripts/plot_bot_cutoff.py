"""Find where events per user stop following the human curve, and chart it.

Reads docs/bot-cutoff/histogram.csv (the output of analyses/bot_cutoff.sql), writes
docs/bot-cutoff/histogram.png and prints the numbers used in docs/bot-cutoff/README.md.
Known bots (by login or seed) are left out, so the curve holds only accounts that volume alone could flag.

Method: on log-log axes the busy part of the histogram is close to a straight line. Fit that line on ordinary
activity, extend it, and call the break the first point from which four bins in a row hold at least twice as many
users as the line predicts. From there, most users are not explained by the human curve.

Run: python scripts/plot_bot_cutoff.py   (needs pandas, numpy and matplotlib)
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

FOLDER = Path(__file__).resolve().parent.parent / "docs" / "bot-cutoff"
BINS_PER_DECADE = 20
BLUE, INK, MUTED, GRID, SURFACE = "#2a78d6", "#0b0b0b", "#52514e", "#e1e0d9", "#fcfcfb"
# histogram: (title, bins the line is fitted on, alternative fits for the sensitivity check)
PANELS = {
    "user_month": ("Events per user per month", (46, 54), [(44, 52), (46, 51), (48, 56), (40, 50)]),
    "user_day": ("Events per user per day", (24, 34), [(20, 30), (26, 35), (28, 36)]),
}


def edge(b):
    return 10 ** (b / BINS_PER_DECADE)


def integers_in_bin(b):
    return np.floor(edge(b + 1) - 1e-6) - np.ceil(edge(b) - 1e-6) + 1


def curve(data, fit):
    """Users per event count, the fitted line, and the ratio between them, by bin."""
    g = data.groupby("bin")[["units"]].sum()
    g["center"] = edge(g.index + 0.5)
    g["density"] = g.units / integers_in_bin(g.index)
    part = g.loc[fit[0]:fit[1]]
    slope, intercept = np.polyfit(np.log10(part.center), np.log10(part.density), 1)
    g["expected"] = 10 ** (intercept + slope * np.log10(g.center))
    g["ratio"] = g.density / g.expected
    return g


def break_point(g, fit, times=2, run=4):
    for b in g.index[g.index > fit[1]]:
        if (g.ratio.reindex(range(b, b + run), fill_value=np.inf) >= times).all():
            return round(edge(b))
    return None


def main():
    data = pd.read_csv(FOLDER / "histogram.csv")
    data = data[~data.named_bot]
    plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "text.color": INK,
                         "axes.labelcolor": MUTED, "xtick.color": MUTED, "ytick.color": MUTED})
    fig, axes = plt.subplots(2, 2, figsize=(12, 8.4), facecolor=SURFACE, height_ratios=[1.25, 1])
    for col, (name, (title, fit, others)) in enumerate(PANELS.items()):
        part = data[data.histogram == name]
        g = curve(part, fit)
        months = {m: curve(d, fit) for m, d in part.groupby("month")}
        found = {m: break_point(c, fit) for m, c in months.items()}
        low, high = min(found.values()), max(found.values())
        print(title, "| all months:", break_point(g, fit), "| by month:", found,
              "| other fits:", [break_point(curve(part, f), f) for f in others])
        for t in (250, 500):
            near = g.loc[int(np.ceil(BINS_PER_DECADE * np.log10(t))):].head(4)
            print(f"  users above the line in the four bins from {t}: "
                  f"{1 - (near.expected * integers_in_bin(near.index)).sum() / near.units.sum():.0%}")

        stable = high <= 5 * low   # a break that moves more than fivefold between months is not a break
        top, bottom = axes[0, col], axes[1, col]
        g = g[(g.center >= 10) & (g.center <= 10000)]
        top.plot(g.center, g.density, color=BLUE, lw=2, label="Actual users")
        line = g[g.center >= edge(fit[0])]
        top.plot(line.center, line.expected, color=MUTED, lw=1.5, ls=(0, (4, 3)), label="Human curve, extended")
        top.set_yscale("log")
        top.set_title(title, loc="left", fontweight="bold", fontsize=12)
        top.legend(frameon=False, loc="upper right")
        for c in months.values():
            c = c[(c.center >= edge(fit[0])) & (c.center <= 10000)]
            bottom.plot(c.center, c.ratio, color=BLUE, lw=1.2, alpha=0.6)
        bottom.axhline(2, color=MUTED, lw=1.2, ls=(0, (4, 3)))
        bottom.text(11, 2.2, "2x the human curve", color=MUTED, fontsize=9)
        bottom.set_yscale("log")
        bottom.set_ylim(0.4, 60)
        bottom.set_yticks([0.5, 1, 2, 5, 10, 50], ["0.5x", "1x", "2x", "5x", "10x", "50x"])
        bottom.minorticks_off()
        bottom.set_xlabel(title + " (log scale)")
        for ax in (top, bottom):
            ax.set_xscale("log")
            ax.set_xlim(10, 10000)
            ax.set_xticks([10, 100, 500, 1000, 10000], ["10", "100", "500", "1,000", "10,000"])
            ax.minorticks_off()
            if stable:
                ax.axvspan(low, high, color=MUTED, alpha=0.13, lw=0)
            ax.set_facecolor(SURFACE)
            ax.grid(color=GRID, lw=0.8)
            ax.set_axisbelow(True)
            ax.spines[:].set_visible(False)
            ax.tick_params(length=0)
        label = f"break: {low:,} to {high:,}" if stable else "no stable break"
        bottom.text(low / 1.08 if stable else 11, 0.44, label, color=INK, fontsize=9.5, ha="right" if stable else "left")
    axes[0, 0].set_ylabel("Users at each event count (log scale)")
    axes[1, 0].set_ylabel("Actual / human curve, one line per month")
    fig.suptitle("Events per day leave the human curve at about 500 to 1,260; events per month have no stable break",
                 x=0.02, ha="left", fontsize=14, fontweight="bold")
    fig.text(0.02, 0.012, "GH Archive public events, Oct 2024 to Apr 2025, accounts not already named as bots. "
             "Shaded: range of the monthly break points.", color=MUTED, fontsize=9)
    fig.tight_layout(rect=(0.01, 0.03, 1, 0.97))
    fig.savefig(FOLDER / "histogram.png", dpi=170, facecolor=SURFACE)


if __name__ == "__main__":
    main()
