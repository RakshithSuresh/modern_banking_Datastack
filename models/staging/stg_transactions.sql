{{ config(materialized = 'view', schema = 'CURATED') }}

select distinct
    raw_data:id::number(38,0)                  as transaction_id,
    raw_data:account_id::number(38,0)          as account_id,
    raw_data:txn_type::string                  as transaction_type,
    raw_data:amount::number(18,2)              as amount,
    raw_data:related_account_id::number(38,0)  as related_account_id,
    raw_data:status::string                    as status,

    convert_timezone(
        'America/Los_Angeles',
        raw_data:created_at::timestamp_tz
    )::timestamp_ntz                           as transaction_time,

    current_timestamp                          as load_timestamp

from {{ source('raw', 'transactions') }}

order by transaction_id asc