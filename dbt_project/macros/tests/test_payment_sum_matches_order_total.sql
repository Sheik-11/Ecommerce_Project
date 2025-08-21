{% test payment_sum_matches_order_total(model, order_id_col, order_total_col, payment_model, payment_order_id_col, payment_amount_col, tolerance =0.01) %}
with orders as (
  select {{ order_id_col }} as order_id, {{ order_total_col }} as order_total
  from {{ model }}
),
payments as (
  select {{ payment_order_id_col }} as order_id, sum({{ payment_amount_col }}) as paid_amount
  from {{ payment_model }}
  group by 1
),
cmp as (
  select o.order_id, o.order_total, coalesce(p.paid_amount,0) as paid_amount
  from orders o
  left join payments p on o.order_id = p.order_id
)
select *
from cmp
where abs(order_total - paid_amount) > {{ tolerance }}
{% endtest %}
