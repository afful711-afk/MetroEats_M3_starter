select
    md5(cast(m.item_id as varchar)) as menu_item_key,
    m.item_id,
    m.item_name,
    m.item_category,
    m.base_price,
    m.catalog_restaurant_id,
    r.restaurant_name as catalog_restaurant_name,
    r.cuisine as catalog_cuisine
from {{ ref('stg_menu_items') }} m
left join {{ ref('stg_restaurants') }} r
    on m.catalog_restaurant_id = r.restaurant_id
