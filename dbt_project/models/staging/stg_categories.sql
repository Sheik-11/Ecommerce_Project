with src as (

    select * 
    from {{ source('raw', 'e_categories') }}

),

renamed as (

    select
        cast(category_id as string)          as category_id,
        trim(category_name)                  as category_name,
        cast(parent_category_id as string)   as parent_category_id,
        current_timestamp()                  as _ingested_at
    from src

)

select * from renamed
