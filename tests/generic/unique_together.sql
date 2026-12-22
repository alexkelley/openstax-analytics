-- The listed columns identify a row together, e.g. a position within a course. Used where
-- a value may repeat in another course but not in the same one.
{% test unique_together(model, columns) %}
select {{ columns | join(', ') }}, count(*) as n
from {{ model }}
group by {{ columns | join(', ') }}
having count(*) > 1
{% endtest %}
