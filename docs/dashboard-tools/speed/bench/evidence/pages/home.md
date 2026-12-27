---
title: Bench
---

{% dropdown id="month" data="daily" value_column="month" initial_value="2026-06" /%}

{% big_value data="daily" value="avg(dau)" fmt="num0" title="Average DAU" filters=["month"] /%}

{% line_chart data="daily" x="event_date" y=["sum(dau)", "sum(wau)", "sum(mau)"] filters=["month"] /%}
