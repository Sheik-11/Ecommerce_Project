with src as (

    select * 
    from {{ source('raw', 'e_reviews') }}

),

renamed as (

    select
        cast(review_id as string)       as review_id,
        cast(customer_id as string)     as customer_id,
        cast(product_id as string)      as product_id,
        cast(rating as int)             as rating,
        review_text,
        cast(review_date as timestamp)  as review_ts,
        lower(status)                   as status,
        current_timestamp()             as _ingested_at
    from src

)

select * from renamed
