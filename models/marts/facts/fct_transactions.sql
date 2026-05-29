{{ config(materialized='incremental', unique_key = 'transaction_id') }}

select
    t.transaction_id,
    t.account_id,
    a.customer_id,
    c.first_name,
    c.last_name,
    t.amount,
    t.related_account_id,
    t.status,
    t.transaction_type,
    t.transaction_time,
     convert_timezone('America/Los_Angeles',current_timestamp)::timestamp_ntz  as load_timestamp
from {{ ref('stg_transactions') }} t
left join {{ ref('stg_accounts')}} a on t.account_id = a.account_id
left join {{ ref('stg_customers')}} c on c.customer_id = a.customer_id


{% if is_incremental() %}
where t.transaction_time > (
    select coalesce(max(transaction_time), '1900-01-01'::timestamp_ntz)
    from {{ this }}
)
{% endif %}