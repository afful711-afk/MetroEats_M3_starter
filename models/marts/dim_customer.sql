-- Customer dimension with Type 2 version history.

select
    dbt_scd_id as customer_key,
    customer_id,
    first_name,
    last_name,
    zip,
    city,
    state,
    loyalty_tier,
    signup_date,
    dbt_valid_from as effective_date,
    dbt_valid_to as expiration_date,
    dbt_valid_to is null as is_current
from {{ ref('snap_customers') }}
