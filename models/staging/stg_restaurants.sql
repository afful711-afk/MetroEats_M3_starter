select
    cast(restaurant_id as integer) as restaurant_id,
    trim(restaurant_name) as restaurant_name,
    lower(trim(cuisine)) as cuisine,
    trim(cast(zip as varchar)) as zip,
    trim(city) as city,
    upper(trim(state)) as state,
    cast(commission_rate as decimal(5,4)) as commission_rate,
    cast(is_active as integer) as is_active
from {{ source('metroeats_raw', 'fp_restaurants') }}
