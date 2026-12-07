select
    cast(item_id as integer) as item_id,
    cast(restaurant_id as integer) as catalog_restaurant_id,
    trim(item_name) as item_name,
    lower(trim(item_category)) as item_category,
    cast(base_price as decimal(10,2)) as base_price
from {{ source('metroeats_raw', 'fp_menu_items') }}
