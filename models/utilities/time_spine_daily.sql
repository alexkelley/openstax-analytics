-- One row per day: the calendar the Semantic Layer (MetricFlow) requires. Cross-database
-- via dbt's date_spine macro.
select cast(date_day as date) as date_day
from (
    {{ dbt.date_spine("day", "cast('2020-01-01' as timestamp)", "cast('2031-01-01' as timestamp)") }}
) spine
