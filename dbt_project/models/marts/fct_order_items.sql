with e as (select * from {{ ref('int_order_items_enriched') }})

select
  {{ generate_surrogate_key(["e.order_item_id"]) }} as order_item_sk,
  e.order_item_id,
  e.order_id,
  e.customer_id,
  e.order_ts,
  e.product_id,
  e.product_name,
  e.brand,
  e.category_id,
  e.category_name,
  e.quantity,
  e.unit_price,
  e.discount_amount,
  e.total_price
from e
