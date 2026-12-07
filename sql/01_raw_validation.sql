-- Execute against the local DuckDB database after load_raw.py.
select 'customers' as source_table, count(*) as row_count from raw.fp_customers
union all select 'restaurants', count(*) from raw.fp_restaurants
union all select 'menu_items', count(*) from raw.fp_menu_items
union all select 'drivers', count(*) from raw.fp_drivers
union all select 'orders', count(*) from raw.fp_orders;

-- Inspect purchasing frequency, including customers without delivered orders.
with customer_orders as (
    select c.customer_id, c.city, count(distinct o.order_id) as delivered_orders
    from raw.fp_customers c
    left join raw.fp_orders o on c.customer_id = o.customer_id
        and lower(trim(o.order_status)) = 'delivered'
        and cast(o.order_datetime as date) >= date '2024-01-01'
        and cast(o.order_datetime as date) < date '2025-01-01'
    group by c.customer_id, c.city
)
select city, count(*) as customers, sum(delivered_orders) as delivered_orders,
       count(*) filter (where delivered_orders >= 2) as repeat_customers,
       min(delivered_orders) as min_orders, max(delivered_orders) as max_orders,
       round(avg(delivered_orders), 4) as avg_orders
from customer_orders group by city order by avg_orders desc;
