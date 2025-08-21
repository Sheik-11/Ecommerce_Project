with p as (select * from {{ ref('stg_products') }}),
c as (select * from {{ ref('int_product_hierarchy') }})

select
  {{ generate_surrogate_key(["p.product_id"]) }} as product_sk,
  p.product_id,
  p.sku,
  p.product_name,
  p.brand,
  p.category_id,
  c.category_name,
  p.status,
  p.created_at,
  p.updated_at,
  p.price,
  p.currency
from p
left join c on p.category_id = c.category_id
