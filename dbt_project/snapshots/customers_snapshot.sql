{% snapshot customers_snapshot %}
{{
  config(
    target_schema='SNAP',
    unique_key='customer_id',
    strategy='timestamp',
    updated_at='signup_ts'
  )
}}
select * from {{ ref('stg_customers') }}
{% endsnapshot %}
