# The "build your own" stack

A chart library is one part of a dashboard. To compare this branch with finished tools, every library is scored inside the same stack.
Only the chart part changes. This is the usual, boring choice for each part, not a tuned one.

| Part | This project (public page) | A company (55 signed-in people) |
| --- | --- | --- |
| BigQuery connection | A script in CI runs the queries with Google's client library and writes JSON files | A server route runs the queries with Google's client library and keeps results in memory |
| Charts | The library | The library |
| Filters and layout | Hand-written page and filter state | The same, plus one request to the server per filter change |
| Scheduled refresh | A scheduled CI workflow | The server's cache expires on a timer |
| Hosting | A static host such as GitHub Pages | One container on a cloud host, always on |
| Sign-in | Not needed | An identity-aware proxy or a sign-in library, connected to the company's accounts |
| Permissions | Not needed | Hand-written checks: who opens which page, and which rows the server returns |
| Services to run | 0 | 1 |

Scored parts (1 ready-made, 0.5 connected or glue code, 0 hand-written):

| Case | BigQuery | Charts | Filters and layout | Refresh | Hosting | Sign-in | Permissions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| This project | 0.5 | by library | 0 | 0.5 | 0.5 | | |
| A company | 0.5 | by library | 0 | 0.5 | 0.5 | 0.5 | 0 |

**Speed.** The public page ships small data files and filters them in the browser, so it is the fastest design here. In the company
version the server must filter rows for each person, so a filter change is a request answered from memory.
How fast it stays, and whether it shows that it is loading, is up to whoever writes it.

**What the price leaves out.** The libraries are free or cheap, but someone has to write, test, secure and maintain the parts marked 0.
That cost shows up under "ready-made parts" and not under price.
