-- Worked example: preserve postal codes as strings and normalize loyalty labels.
select
    cast(customer_id as integer) as customer_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    trim(email) as email,
    trim(phone) as phone,
    trim(zip) as zip,
    trim(city) as city,
    upper(trim(state)) as state,
    lower(trim(loyalty_tier)) as loyalty_tier,
    cast(signup_date as date) as signup_date
from {{ source('metroeats_raw', 'fp_customers') }}
