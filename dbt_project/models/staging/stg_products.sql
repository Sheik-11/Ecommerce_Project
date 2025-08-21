with src as (

    select * 
    from {{ source('raw', 'e_products') }}

),

renamed as (

    select
        cast(product_id as string)       as product_id,
        trim(sku)                        as sku,
        trim(product_name)               as product_name,
        description,
        cast(category_id as string)      as category_id,
        trim(brand)                      as brand,
        cast(price as decimal(18,2))     as price,
        upper(currency)                  as currency,
        cast(stock_quantity as int)      as stock_quantity,
        cast(created_at as timestamp)    as created_at,
        cast(updated_at as timestamp)    as updated_at,
        lower(status)                    as status,
        current_timestamp()              as _ingested_at
    from src

)

select * from renamed
