# Where does human activity end?

Question: v2 flags an account as a likely bot when it has more than 500 events in any one day. Is there a point in
the data that supports that number, or a better one?

**Answer: the break is in events per day, at about 160 to 280, not in events per month. The data supports a cutoff
of 250 events a day.** 500 is a stricter choice on the same curve. The rule has not been changed here.

![Events per user, by month and by day](histogram.png)

## Method
- Data: Dec 2025 to Jun 2026, 766.9M events from 21.1M accounts, histogrammed by `analyses/bot_cutoff.sql`.
- Accounts already named as bots (login or seed list) are left out of the curve: volume only has to find the others.
- On log-log axes the busy part of the histogram is close to a straight line. The line is fitted on ordinary
  activity (16 to 56 events a day; 200 to 562 a month) and extended.
- The break is where four bins in a row hold at least twice the users the line predicts. From there, most users are
  not explained by the human curve.
- `python scripts/plot_bot_cutoff.py` redraws the chart and prints the break points.

## Result
| | Events per month | Events per day |
| --- | --- | --- |
| Break, all months together | 2,818 | 224 |
| Break, month by month | 1,259 to 6,310 | 158 to 282 |
| Break, with the line fitted on other ranges | 1,778 to 3,162 | 224 to 251 |
| Users above the line, just past 250 | none | 66% |
| Users above the line, just past 500 | 6% | 85% |

A month mixes steady people with accounts that ran a script for one afternoon, so the two populations blur.
A day separates them.

## Candidate cutoffs
Flagged account-days leave out accounts already named as bots.

| Rule | Account-days over the cutoff | Reading |
| --- | --- | --- |
| over 250 a day | 124,003 | first round number past the break; about 1 in 3 near the cutoff could still be human |
| over 500 a day (today) | 65,075 | about 1 in 7 near the cutoff could still be human; misses the 250 to 500 group |

| Rule | Accounts it finds | Of those, also found by today's rule |
| --- | --- | --- |
| over 500 a day (today) | 9,826 | |
| over 500 a month | 33,513 | 9,501 |
| over 1,000 a month | 14,778 | 7,592 |

## Limits
- "Above the line" means "not explained by the human curve", which is an assumption about its shape, not a label.
  People who let an agent work under their own account land there too.
- Weekend share does not settle it: it never shows a clean step at the cutoff.
- The flag covers an account's whole history, so a single busy day removes a person from every month.
- The histogram counts account-days, so it cannot say how many distinct accounts 250 would add (at most 58,928) or
  how far DAU would move. That needs one more small query before the rule changes.
