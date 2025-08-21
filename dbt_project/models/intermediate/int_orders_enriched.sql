with o as (select * from {{ ref('stg_orders') }}),
p as (select * from {{ ref('stg_payments') }}),
s as (select * from {{ ref('stg_shipments') }}),

pay as (
  select order_id,
         sum(case when payment_status = 'successful' then amount else 0 end) as paid_amount,
         max(payment_ts) as last_payment_ts
  from p
  group by 1
),
ship as (
  select order_id,
         min(ship_ts) as first_ship_ts,
         max(delivery_ts) as delivered_ts,
         max(case when status = 'delivered' then 1 else 0 end) as delivered_flag
  from s
  group by 1
)
select
  o.order_id,
  o.customer_id,
  o.order_ts,
  o.status as order_status,
  o.total_amount,
  o.currency,
  o.payment_method,
  pay.paid_amount,
  {{ safe_divide('pay.paid_amount','o.total_amount', 0) }} as paid_ratio,
  ship.first_ship_ts,
  ship.delivered_ts,
  ship.delivered_flag
from o
left join pay on o.order_id = pay.order_id
left join ship on o.order_id = ship.order_id
