{% snapshot accounts_snapshot %}

{{
    config(
        target_database = 'MODERNBANKING',
        target_schema = 'GOLD',
        unique_key = 'account_id',
        strategy = 'check',
        check_cols = ['account_type', 'balance']
    )
}}

select *
from {{ ref('stg_accounts') }}

{% endsnapshot %}