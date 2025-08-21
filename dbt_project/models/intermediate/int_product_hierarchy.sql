with cats as (select * from {{ ref('stg_categories') }}),
cte as (
  select
    c.category_id,
    c.category_name,
    c.parent_category_id,
    cast(null as string) as grandparent_id
  from cats c
),
joined as (
  select
    c.category_id,
    c.category_name,
    c.parent_category_id,
    p.parent_category_id as grandparent_id
  from cats c
  left join cats p on c.parent_category_id = p.category_id
)
select * from joined
