with p as (select * from {{ ref('stg_payments') }})

select
  {{ generate_surrogate_key(["p.payment_id"]) }} as payment_sk,
  p.payment_id,
  p.order_id,
  p.payment_ts,
  p.payment_method,
  p.amount,
  p.currency,
  p.payment_status,
  p.transaction_ref
from p
