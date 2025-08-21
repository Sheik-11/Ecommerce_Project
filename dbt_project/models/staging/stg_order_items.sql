with src as (

    select * 
    from {{ source('raw', 'e_order_items') }}

),

renamed as (

    select
        cast(order_item_id as string)        as order_item_id,
        cast(order_id as string)             as order_id,
        cast(product_id as string)           as product_id,
        cast(quantity as int)                as quantity,
        cast(unit_price as decimal(18,2))    as unit_price,
        cast(discount_amount as decimal(18,2)) as discount_amount,
        cast(total_price as decimal(18,2))   as total_price,
        current_timestamp()                  as _ingested_at
    from src

)

select * from renamed
