with o as (select * from {{ ref('int_orders_enriched') }})

select
  {{ generate_surrogate_key(["o.order_id"]) }} as order_sk,
  o.order_id,
  o.customer_id,
  o.order_ts,
  date_trunc('day', o.order_ts) as order_date,
  o.order_status,
  o.total_amount,
  o.currency,
  o.payment_method,
  o.paid_amount,
  o.paid_ratio,
  o.first_ship_ts,
  o.delivered_ts,
  o.delivered_flag
from o
