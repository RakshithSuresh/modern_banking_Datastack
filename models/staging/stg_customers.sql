{{ config(materialized = 'view', schema = 'CURATED') }}

with ranked as (

    select
        raw_data:id::number(38,0)                as customer_id,
        raw_data:first_name::string        as first_name,
        raw_data:last_name::string         as last_name,
        raw_data:email::string             as email,
        convert_timezone(
            'America/Los_Angeles',
            raw_data:created_at::timestamp_tz
        )::timestamp_ntz as created_at,
        current_timestamp                  as load_timestamp,

        row_number() over (
            partition by raw_data:id::number(38,0)
            order by raw_data:created_at::timestamp_tz desc
        ) as rn
    from {{ source('raw', 'customers') }}

)

select
    customer_id,
    first_name,
    last_name,
    email,
    created_at,
    load_timestamp
from ranked
where rn = 1
order by customer_id asc