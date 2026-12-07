{% snapshot snap_customer_demo %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='check',
        check_cols=['loyalty_tier']
    )
}}

select
    customer_id,
    case
        when customer_id = 1
        then '{{ var("demo_tier", "bronze") }}'
        else loyalty_tier
    end as loyalty_tier
from {{ ref('stg_customers') }}
where customer_id = 1

{% endsnapshot %}
