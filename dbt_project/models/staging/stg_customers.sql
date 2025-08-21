with src as (

    select * 
    from {{ source('raw', 'e_customers') }}

),

renamed as (

    select
        cast(customer_id as string)                  as customer_id,
        trim(first_name)                             as first_name,
        trim(last_name)                              as last_name,
        lower(trim(email))                           as email,
        regexp_replace(phone_number, '[^0-9+]', '')  as phone_number,
        try_to_date(dob)                             as dob,
        upper(gender)                                as gender,
        cast(signup_date as timestamp)               as signup_ts,
        trim(address_line1)                          as address_line1,
        trim(address_line2)                          as address_line2,
        trim(city)                                   as city,
        trim(state)                                  as state,
        trim(country)                                as country,
        trim(zipcode)                                as zipcode,
        trim(loyalty_program)                        as loyalty_program,
        lower(account_status)                        as account_status,
        current_timestamp()                          as _ingested_at
    from src

)

select * from renamed
