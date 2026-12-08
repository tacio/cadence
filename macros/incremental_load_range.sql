{#-
  Which days an incremental model (re)loads on this run. Returns a dict with `start` and `end`
  as 'YYYY-MM-DD' strings. Both are plain strings, so the SQL that uses them holds literal dates:
  BigQuery can only prune GH Archive day tables (_TABLE_SUFFIX) and partitions with constants.

  - Full refresh or first run: the whole window, window_start to window_end.
  - Incremental run: from the last loaded day minus `lookback_days` to window_end. The last loaded
    day is reloaded on purpose: GH Archive files for a day can land late, and insert_overwrite makes
    a reload idempotent (the partition is replaced, never appended to).
  - `load_start` / `load_end` vars override both, for batched backfills
    (see scripts/backfill_base_user_day.sh) and for reprocessing a range by hand.

  The last loaded day comes from INFORMATION_SCHEMA.PARTITIONS (table metadata, a 10 MB minimum
  bill) instead of `select max(activity_date)`, which would scan the date column of every partition.
-#}
{% macro incremental_load_range(partition_column='activity_date', lookback_days=var('lookback_days', 1)) %}
  {%- set window_start = var('window_start') -%}
  {%- set window_end = var('window_end') -%}
  {%- set start = window_start -%}

  {%- if is_incremental() and execute -%}
    {%- set last_loaded_sql -%}
      select format_date('%Y-%m-%d', date_sub(max(parse_date('%Y%m%d', partition_id)), interval {{ lookback_days }} day))
      from `{{ this.database }}.{{ this.schema }}.INFORMATION_SCHEMA.PARTITIONS`
      where table_name = '{{ this.identifier }}'
        and partition_id not in ('__NULL__', '__UNPARTITIONED__')
        and total_rows > 0
    {%- endset -%}
    {%- set last_loaded = run_query(last_loaded_sql).columns[0].values()[0] -%}
    {%- if last_loaded and last_loaded > window_start -%}
      {%- set start = last_loaded -%}
    {%- endif -%}
  {%- endif -%}

  {{ return({
    'start': var('load_start', start),
    'end': var('load_end', window_end),
  }) }}
{% endmacro %}


{#-
  'YYYY-MM-DD' -> 'YYMMDD': the _TABLE_SUFFIX of githubarchive.day.20YYMMDD under the `20*` wildcard.
  (`day.*` cannot be used: the dataset also holds a view, `yesterday`, and wildcards cannot read views.)
-#}
{% macro gharchive_day_suffix(iso_date) %}{{ return((iso_date | replace('-', ''))[2:]) }}{% endmacro %}
