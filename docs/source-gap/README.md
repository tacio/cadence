# Why v2 uses September 2024 to April 2025

GH Archive stopped capturing a large share of GitHub's public events on 24 May 2025 and has got worse since.
v2 was first built on Nov 2025 to Jun 2026 and showed monthly active users falling 11% from April to June. Most of
that fall was the source losing events, not people leaving GitHub. So v2 uses the last months before the break.

![Daily events and stars in GH Archive, before and after the break](source-gap.png)

## What gave it away
The daily total looked healthy, which is why the first check missed it. Three other views did not:

1. **The mix.** From January to June 2026 the total stayed at 3.5 to 3.7M events a day, while stars fell from 95K to
   10K, pull request events from 415K to 51K and issue events from 194K to 28K a day. Pushes rose from 2.4M to 3.2M.
2. **The weekend.** People work less on weekends. Weekend days have 13 to 22% fewer events than weekdays in every
   month of Sep 2024 to Apr 2025, and within 4% of weekdays in every month of Nov 2025 to Jun 2026. A flat line where
   there should be a dip is what a limit on capture looks like.
3. **An independent source.** A separate project of mine records star counts straight from GitHub. For 62,468 repos
   over about three days in late June 2026, stars grew by 480,964. GH Archive holds 8,054 of them: **1.7%**.
   The rate is the same for small and large repos.

Pushes suffer too: in the same week GH Archive held roughly 25 to 45% of the last pushes of 12,758 popular repos,
depending on how closely times must match and whether branch and tag events count.

Others have [reported the star loss](https://github.com/igrigorik/gharchive.org/issues/320). The cause is not known.

## When it started
GH Archive held 5.02M events on Friday 23 May 2025 and 3.42M on Saturday 24 May, and stayed at 3.4 to 3.6M through the
end of the month. The new window ends 23 days before.

## Is the new window complete?
It looks healthy, but this is not proven.
- All 242 days are present, and no day is more than 25% below the same weekday a week before and after.
- Stars run at 193K to 231K a day and pushes at 2.9M to 3.6M.
- The weekend dip is there every month.
- Not checked: capture against GitHub's own star dates, because GitHub's API did not return them.
- To watch: issue events surge on 57 days between 7 Oct 2024 and 22 Feb 2025, up to 706K a day against a median of 94K.
  On the peak day one account made 92% of them, and the accounts
  already flagged as bots made 94%. In November, 87K accounts not flagged (1.5% of active users) did nothing but issue
  events, so the effect on active users is at most small.

## What it means for the numbers
- v2 describes GitHub in Oct 2024 to Apr 2025 (September is the warm-up month). It says nothing about 2026.
- Working with the damaged months is left for a later version. Two leads: count only pushes, which fell 1% from April
  to June 2026 where any event fell 11%; and estimate the capture rate from an independent source and correct for it.

## Files
- `event_types_daily_2024_09_2025_04.csv`: events per day and type, from GH Archive
- `event_groups_daily_2025_11_2026_06.csv`: events per day by group, from base_user_day (prs includes reviews;
  issues includes issue comments)
- `python scripts/plot_source_gap.py` redraws the chart
