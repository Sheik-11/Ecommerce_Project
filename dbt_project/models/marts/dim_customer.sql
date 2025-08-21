with c as (select * from {{ ref('stg_customers') }}),
agg as (select * from {{ ref('int_customer_orders_agg') }})

select
  {{ generate_surrogate_key(["c.customer_id"]) }} as customer_sk,
  c.customer_id,
  c.first_name,
  c.last_name,
  c.email,
  c.phone_number,
  c.dob,
  c.gender,
  c.signup_ts,
  c.city, c.state, c.country, c.zipcode,
  c.loyalty_program,
  c.account_status,
  a.first_order_date,
  a.last_order_date,
  a.order_count,
  a.total_spent,
  a.avg_order_value
from c
left join agg a on c.customer_id = a.customer_id

