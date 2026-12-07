-- Ensure tips and header attributes are consistent within each order.
select order_id
from {{ ref('stg_orders') }}
group by order_id
having count(distinct tip)
       + max(case when tip is null then 1 else 0 end) > 1
    or count(distinct customer_id) <> 1
    or count(distinct restaurant_id) <> 1
    or count(distinct driver_id) <> 1
    or count(distinct order_datetime) <> 1
    or count(distinct payment_method) <> 1
    or count(distinct order_status) <> 1
