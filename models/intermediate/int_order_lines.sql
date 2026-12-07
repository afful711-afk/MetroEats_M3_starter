-- Preserve individual order lines and identify data quality issues.

select
    o.*,
    m.catalog_restaurant_id,
    c.city as canonical_customer_city,
    c.state as canonical_customer_state,

    case when o.quantity = 99
        then true else false
    end as is_unusual_quantity,

    case when o.restaurant_id <> m.catalog_restaurant_id
        then true else false
    end as is_restaurant_mismatch,

    case when o.customer_city <> c.city
        then true else false
    end as is_customer_city_mismatch,

    case when cast(o.order_datetime as date) < c.signup_date
        then true else false
    end as is_before_customer_signup,

    case when cast(o.order_datetime as date) < d.hire_date
        then true else false
    end as is_before_driver_hire,

    case when o.discount is null
        then true else false
    end as is_discount_missing

from {{ ref('stg_orders') }} o

left join {{ ref('stg_menu_items') }} m
    on o.item_id = m.item_id

left join {{ ref('stg_customers') }} c
    on o.customer_id = c.customer_id

left join {{ ref('stg_drivers') }} d
    on o.driver_id = d.driver_id
