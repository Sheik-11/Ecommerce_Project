{% test unique_across_columns(model, column_list) %}
with dupes as (
  select {{ column_list | join(', ') }}, count(*) as cnt
  from {{ model }}
  group by {{ column_list | join(', ') }}
  having count(*) > 1
)
select *
from {{ model }} m
join dupes d
  on {% for c in column_list %}
       m.{{ c }} = d.{{ c }}{% if not loop.last %} and {% endif %}
     {% endfor %}
{% endtest %}
