select
    md5(cast(restaurant_id as varchar)) as restaurant_key,
    restaurant_id,
    restaurant_name,
    cuisine,
    zip,
    city,
    state,
    commission_rate,
    is_active
from {{ ref('stg_restaurants') }}
