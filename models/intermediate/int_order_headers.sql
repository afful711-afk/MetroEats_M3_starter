-- One row per distinct order.
-- Keep tips at order grain to prevent double-counting.

select
    order_id,
    min(order_datetime) as order_datetime,
    min(customer_id) as customer_id,
    min(restaurant_id) as restaurant_id,
    min(driver_id) as driver_id,
    min(payment_method) as payment_method,
    min(order_status) as order_status,
    max(tip) as tip,
    count(*) as order_line_count,
    sum(line_total) as gross_ordered_value,
    count(*) filter (where quantity = 99) as unusual_quantity_count
from {{ ref('stg_orders') }}
group by order_id
