with src as (

    select * 
    from {{ source('raw', 'E_SHIPMENTS') }}

),

renamed as (

    select
        cast(shipment_id as string)        as shipment_id,
        cast(order_id as string)           as order_id,
        trim(carrier)                      as carrier,
        trim(tracking_number)              as tracking_number,
        cast(ship_date as timestamp)       as ship_ts,
        cast(delivery_date as timestamp)   as delivery_ts,
        lower(status)                      as status,
        cast(shipping_cost as decimal(18,2)) as shipping_cost,
        current_timestamp()                as _ingested_at
    from src

)

select * from renamed
