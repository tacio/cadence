---
title: GitHub user activity
---

```js
import {calendar, calendarTable, monthPicker} from "./components/calendar.js";
import * as charts from "./components/charts.js";

// Framework's page shell has no language and blocks zooming on phones, so fix both.
document.documentElement.lang = "en";
document.querySelector("meta[name=viewport]").content = "width=device-width, initial-scale=1";

// Framework can't bundle a font from the stylesheet, so the page adds it here.
const font = new FontFace("Mona Sans", `url(${FileAttachment("./fonts/mona-sans-latin-wdth-normal.woff2").href})`, {weight: "200 900", stretch: "75% 125%"});
document.fonts.add(font);
font.load();

const data = FileAttachment("./data/dashboard.json").json();
```

```js
const picker = monthPicker(data.monthly.map((d) => d.month));
const month = Generators.input(picker);
```

<header class="hero">
<h1>GitHub works Monday to Friday</h1>
<p class="deck">About 740,000 users are active on an average weekday, and 26% fewer on a Saturday or Sunday. Each square is one day, from October 2024 to April 2025.</p>

<div>${calendar(data.daily, picker)}</div>

</header>

<div class="filter">${picker}</div>

<section class="now" aria-live="polite">${charts.tiles(data.monthly, month)}</section>

<section>
<h2>The holidays cost over half a million users, and spring brought back more</h2>
<p>Monthly active users fell to 5.19M in mid-January and reached 6.43M at the end of March. Each line counts the users active in the last 28 days, 7 days or single day.</p>

<div>${resize((width) => charts.reach(data.daily, month, width))}</div>

<div>${charts.reachTable(data.daily)}</div>

</section>

<section class="pair">
<div>
<h2>About 3 million users leave every month, and as many arrive</h2>
<p>Retained users were also active the month before. Resurrected users came back after a gap. Churned users, below the line, were active the month before and then were not.</p>

<div>${charts.lifecycleLegend()}</div>

<div>${resize((width) => charts.lifecycle(data.lifecycle, month, width))}</div>

<div>${charts.lifecycleTable(data.lifecycle)}</div>

</div>
<div>
<h2>Fewer than one new user in four comes back the next month</h2>
<p>Share of each month's new users who were active again one or more months later. After two months the loss slows down.</p>

<div>${charts.retention(data.retention, month)}</div>

</div>
</section>

<section class="pair">
<div>
<h2>Almost half of all users show up on a single day</h2>
<p>Users active in the 28 days to the end of the chosen month, by how many of those days they were active.</p>

<div>${resize((width) => charts.depth(data.l28, month, width))}</div>

<div>${charts.depthTable(data.l28, month)}</div>

</div>
<div>
<h2>Two accounts in a thousand make over 40% of the activity</h2>
<p>These are bots, and every other chart on this page leaves them out. An account counts as a bot because of its name, or because it made over 500 events in one day.</p>

<div>${charts.bots(data.accounts, month)}</div>

<div>${charts.botsTable(data.accounts, month)}</div>

</div>
</section>

<footer>
<p>Source: <a href="https://www.gharchive.org">GH Archive</a>, public events only, days in UTC. The data ends in April 2025 because GH Archive has been <a href="https://github.com/tacio/cadence/blob/main/docs/source-gap/README.md">losing events since 24 May 2025</a>.</p>
<p>Built from the dbt models in <a href="https://github.com/tacio/cadence">tacio/cadence</a>. This page is a trial; the current dashboard is <a href="https://tacio.github.io/cadence/dashboard/">here</a>.</p>
</footer>
