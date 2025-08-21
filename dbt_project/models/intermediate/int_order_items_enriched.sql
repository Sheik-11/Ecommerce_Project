with items as (select * from {{ ref('stg_order_items') }}),
orders as (select * from {{ ref('stg_orders') }}),
products as (select * from {{ ref('stg_products') }}),
cats as (select * from {{ ref('int_product_hierarchy') }}),

joined as (
  select
    i.order_item_id,
    i.order_id,
    o.customer_id,
    o.order_ts,
    o.status as order_status,
    o.currency as order_currency,
    i.product_id,
    p.product_name,
    p.brand,
    p.category_id,
    c.category_name,
    i.quantity,
    i.unit_price,
    i.discount_amount,
    i.total_price
  from items i
  left join orders o  on i.order_id = o.order_id
  left join products p on i.product_id = p.product_id
  left join cats c on p.category_id = c.category_id
)
select * from joined
