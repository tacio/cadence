# Where does human activity end?

Question: v2 flags an account as a likely bot when it has more than 500 events in any one day. Is there a point in
the data that supports that number, or a better one?

**Answer: 500 holds up. Events per day leave the human curve at about 630, and between 500 and 1,260 depending on
the month. Events per month have no stable break.** The exact number matters little: any cutoff from 150 to 1,000
moves April's average DAU by less than 1% and its MAU by 0.2% or less. The rule stays at 500 (decided 2027-01-01).

![Events per user, by month and by day](histogram.png)

## Method
- Data: Oct 2024 to Apr 2025, 1,103.7M events from 19.9M accounts, histogrammed by `analyses/bot_cutoff.sql`.
- Accounts already named as bots (login or seed list) are left out of the curve: volume only has to find the others.
- On log-log axes the busy part of the histogram is close to a straight line. The line is fitted on ordinary
  activity (16 to 56 events a day; 200 to 562 a month) and extended.
- The break is where four bins in a row hold at least twice the users the line predicts. From there, most users are
  not explained by the human curve.
- `python scripts/plot_bot_cutoff.py` redraws the chart and prints the break points.

## Result
| | Events per month | Events per day |
| --- | --- | --- |
| Break, all months together | 12,589 | 631 |
| Break, month by month | 3,981 to 12,589, and none in April | 501 to 1,259 |
| Break, with the line fitted on other ranges | 7,079 to 17,783 | 794 to 4,467 |

How many users near a cutoff the human curve doesn't explain, counting events per day:

| From | Not explained by the curve |
| --- | --- |
| 250 | 2% |
| 400 | 34% |
| 500 | 44% |
| 750 | 71% |
| 1,000 | 80% |

At 250, almost everyone near the cutoff still looks human. At 500 it is close to a coin toss, and past about 630 most are not.

## What each cutoff would change
Accounts flagged are over the whole window, beyond the ones already named as bots (`analyses/bot_cutoff_impact.sql`).

| Over this many events in a day | Accounts flagged | Average DAU, April | MAU, end of April | Events left in April |
| --- | --- | --- | --- | --- |
| 150 | 27,064 | -0.73% | -0.20% | -5.7% |
| 250 | 13,292 | -0.24% | -0.06% | -2.7% |
| 400 | 7,898 | -0.05% | -0.01% | -0.7% |
| **500 (today)** | **6,307** | **741,108** | **6,409,216** | **96.4M** |
| 750 | 4,217 | +0.06% | +0.02% | +1.5% |
| 1,000 | 3,073 | +0.10% | +0.03% | +2.8% |

## The first answer was wrong
The same analysis on Dec 2025 to Jun 2026 put the break at 158 to 282 events a day and pointed to a cutoff of 250.
Those months are the ones in which GH Archive was [losing events](../source-gap/README.md), and an uneven loss probably
bent the curve. The method didn't change; the data did.

## Limits
- "Not explained by the curve" is an assumption about its shape, not a label. People who let a script or an agent
  work under their own account land there too.
- The break depends on where the line is fitted. The other ranges tried all put it higher than 631, never lower.
- The flag covers an account's whole history, so a single busy day removes a person from every month.
- The impact on DAU, MAU and events was measured for April only.
- Volume finds only the loud bots. A quiet bot that makes 20 events a day passes any cutoff.
