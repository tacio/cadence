"""Chart what GH Archive stopped capturing: daily events and stars, before and after 24 May 2025.

Reads the two daily count files in docs/source-gap, writes docs/source-gap/source-gap.png.
Run: python scripts/plot_source_gap.py   (needs pandas and matplotlib)
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.dates as mdates
import matplotlib.pyplot as plt
import pandas as pd

FOLDER = Path(__file__).resolve().parent.parent / "docs" / "source-gap"
BLUE, INK, MUTED, GRID, SURFACE = "#2a78d6", "#0b0b0b", "#52514e", "#e1e0d9", "#fcfcfb"


def main():
    before = pd.read_csv(FOLDER / "event_types_daily_2024_09_2025_04.csv", parse_dates=["activity_date"])
    before = before.pivot_table(index="activity_date", columns="event_type", values="events", aggfunc="sum")
    before = pd.DataFrame({"events": before.sum(axis=1), "stars": before["WatchEvent"]})
    after = pd.read_csv(FOLDER / "event_groups_daily_2025_11_2026_06.csv", parse_dates=["activity_date"])
    after = after.set_index("activity_date")[["events", "stars"]]

    plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "text.color": INK,
                         "xtick.color": MUTED, "ytick.color": MUTED})
    fig, axes = plt.subplots(2, 1, figsize=(11, 6.6), sharex=True, facecolor=SURFACE)
    panels = [("events", 1e6, "All public events per day (millions)", 7),
              ("stars", 1e3, "Stars per day (thousands)", 300)]
    for ax, (column, unit, title, top) in zip(axes, panels):
        for part in (before, after):
            ax.plot(part.index, part[column] / unit, color=BLUE, lw=1.4)
        ax.axvspan(before.index.max(), after.index.min(), color=MUTED, alpha=0.10, lw=0)
        ax.axvline(pd.Timestamp("2025-05-24"), color=MUTED, lw=1.2, ls=(0, (4, 3)))
        ax.set_ylim(0, top)
        ax.set_title(title, loc="left", fontsize=11, fontweight="bold")
        ax.set_facecolor(SURFACE)
        ax.grid(axis="y", color=GRID, lw=0.8)
        ax.set_axisbelow(True)
        ax.spines[:].set_visible(False)
        ax.tick_params(length=0)
    axes[0].text(pd.Timestamp("2025-05-30"), 1.0, "24 May 2025:\n5.0M to 3.4M\novernight", color=INK, fontsize=9.5)
    axes[0].text(pd.Timestamp("2025-08-12"), 6.3, "not loaded", color=MUTED, fontsize=9)
    axes[0].text(pd.Timestamp("2024-09-05"), 0.4, "v2 window: weekends dip 13 to 22%", color=INK, fontsize=9.5)
    axes[0].text(pd.Timestamp("2025-11-05"), 0.4, "Weekends no longer dip: within 4% of weekdays", color=INK, fontsize=9.5)
    axes[1].xaxis.set_major_locator(mdates.MonthLocator(interval=2))
    axes[1].xaxis.set_major_formatter(mdates.DateFormatter("%b %Y"))
    fig.suptitle("GH Archive lost a third of daily events overnight, then most of its stars",
                 x=0.02, ha="left", fontsize=14, fontweight="bold")
    fig.text(0.02, 0.012, "Daily rows in GH Archive, bots included.", color=MUTED, fontsize=9)
    fig.tight_layout(rect=(0.01, 0.03, 1, 0.97))
    fig.savefig(FOLDER / "source-gap.png", dpi=170, facecolor=SURFACE)


if __name__ == "__main__":
    main()
