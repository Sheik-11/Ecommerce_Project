with src as (

    select * 
    from {{ source('raw', 'e_payments') }}

),

renamed as (

    select
        cast(payment_id as string)        as payment_id,
        cast(order_id as string)          as order_id,
        cast(payment_date as timestamp)   as payment_ts,
        lower(payment_method)             as payment_method,
        cast(amount as decimal(18,2))     as amount,
        upper(currency)                   as currency,
        lower(payment_status)             as payment_status,
        trim(transaction_ref)             as transaction_ref,
        current_timestamp()               as _ingested_at
    from src

)

select * from renamed
