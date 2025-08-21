-- Simple date dimension built from order dates
with bounds as (
  select
    date_trunc('day', min(order_ts)) as min_date,
    date_trunc('day', max(order_ts)) as max_date
  from {{ ref('stg_orders') }}
),
spine as (
  select dateadd(day, seq4(), (select min_date from bounds)) as date_day
  from table(generator(rowcount => 20000))
  where date_day <= (select max_date from bounds)
)
select
  date_day as date_day,
  extract(year from date_day) as year,
  extract(quarter from date_day) as quarter,
  extract(month from date_day) as month,
  to_char(date_day, 'Mon') as month_name,
  extract(day from date_day) as day_of_month,
  to_char(date_day, 'DY') as day_name,
  case when dayofweek(date_day) in (6,0) then 1 else 0 end as is_weekend
from spine
