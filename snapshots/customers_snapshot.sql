{% snapshot customers_snapshot %}

{{
    config(
        target_database = 'MODERNBANKING',
        target_schema = 'GOLD',
        unique_key = 'customer_id',
        strategy = 'check',
        check_cols = ['first_name','last_name','email']
    )
}}

select *
from {{ ref('stg_customers') }}

{% endsnapshot %}