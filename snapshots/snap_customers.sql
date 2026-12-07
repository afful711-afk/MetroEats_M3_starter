{% snapshot snap_customers %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'state', 'zip', 'loyalty_tier']
    )
}}

select *
from {{ ref('stg_customers') }}

{% endsnapshot %}
