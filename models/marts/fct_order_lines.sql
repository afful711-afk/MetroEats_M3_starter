-- Grain: one row per recorded order line.
-- Tips are excluded to prevent double-counting.

select
    l.order_line_key,
    l.source_row_id,
    l.order_id,
    l.line_number,
    o.customer_key,
    o.restaurant_key,
    cr.restaurant_key as catalog_restaurant_key,
    m.menu_item_key,
    o.driver_key,
    o.date_key,
    l.order_status,
    l.payment_method,
    l.quantity,
    l.unit_price,
    l.line_total as gross_ordered_value,
    l.discount,
    1 as line_count,
    l.customer_city as source_customer_city,
    l.is_unusual_quantity,
    l.is_restaurant_mismatch,
    l.is_customer_city_mismatch,
    l.is_before_customer_signup,
    l.is_before_driver_hire,
    l.is_discount_missing,
    f.is_duplicate_record,
    o.is_baseline_customer_attribution

from {{ ref('int_order_line_keys') }} l

left join {{ ref('fct_orders') }} o
    on l.order_id = o.order_id

left join {{ ref('dim_menu_item') }} m
    on l.item_id = m.item_id

left join {{ ref('dim_restaurant') }} cr
    on l.catalog_restaurant_id = cr.restaurant_id

left join {{ ref('stg_order_duplicate_flags') }} f
    on l.source_row_id = f.source_row_id
