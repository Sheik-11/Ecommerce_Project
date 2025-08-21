with src as (

    select * 
    from {{ source('raw', 'e_inventory') }}

),

renamed as (

    select
        cast(warehouse_id as string)     as warehouse_id,
        cast(product_id as string)       as product_id,
        cast(stock_level as int)         as stock_level,
        cast(last_restock_date as timestamp) as last_restock_ts,
        current_timestamp()              as _ingested_at
    from src

)

select * from renamed
