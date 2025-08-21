with src as (

    select * 
    from {{ source('raw', 'e_orders') }}

),

renamed as (

    select
        cast(order_id as string)             as order_id,
        cast(customer_id as string)          as customer_id,
        cast(order_date as timestamp)        as order_ts,
        lower(status)                        as status,
        cast(total_amount as decimal(18,2))  as total_amount,
        upper(currency)                      as currency,
        lower(payment_method)                as payment_method,
        cast(shipping_address_id as string)  as shipping_address_id,
        cast(billing_address_id as string)   as billing_address_id,
        current_timestamp()                  as _ingested_at
    from src

)

select * from renamed
