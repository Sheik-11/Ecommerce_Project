{% test valid_status_values(model, column_name, allowed_values) %}
select *
from {{ model }}
where {{ column_name }} is not null
  and {{ column_name }} not in ({{ allowed_values | join(", ") }})
{% endtest %}
