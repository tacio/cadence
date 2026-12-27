-- Stand-in for BigQuery: every query on this view waits one second first.
create table daily_rows (event_date date, month text, dau int, wau int, mau int);
copy daily_rows from '/data/daily.csv' csv header;
create view daily as
select d.event_date, d.month, d.dau, d.wau, d.mau
from (select pg_sleep(1)) as wait cross join daily_rows as d;
