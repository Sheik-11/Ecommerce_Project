with o as (select * from {{ ref('stg_orders') }}),
oi as (select * from {{ ref('stg_order_items') }}),

per_order as (
  select
    o.customer_id,
    o.order_id,
    o.order_ts::date as order_date,
    o.total_amount,
    count(*) over (partition by o.customer_id) as orders_lifetime
  from o
),
agg as (
  select
    customer_id,
    min(order_date) as first_order_date,
    max(order_date) as last_order_date,
    count(distinct order_id) as order_count,
    sum(total_amount) as total_spent,
    avg(total_amount) as avg_order_value
  from per_order
  group by 1
)
select * from agg
