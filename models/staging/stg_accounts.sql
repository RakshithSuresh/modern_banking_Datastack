{{ config(materialized = 'view', schema = 'CURATED') }}

with ranked as (

    select
        raw_data:id::number(38,0)                  as account_id,
        raw_data:customer_id::number(38,0)         as customer_id,
        raw_data:account_type::string              as account_type,
        raw_data:balance::number(18,2)             as balance,
        raw_data:currency::string                  as currency,
        convert_timezone(
            'America/Los_Angeles',
            raw_data:created_at::timestamp_tz
       )::timestamp_ntz as created_at,
        current_timestamp                          as load_timestamp,

        row_number() over (
            partition by raw_data:id::number(38,0)
            order by raw_data:created_at::timestamp_tz desc
        ) as rn

    from {{ source('raw', 'accounts') }}

)

select
    account_id,
    customer_id,
    account_type,
    balance,
    currency,
    created_at,
    load_timestamp

from ranked
where rn = 1
order by account_id asc