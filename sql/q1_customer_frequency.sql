-- Q1: Rank cities by customer purchasing frequency.
-- Include all registered customers in the denominator.
-- Use distinct delivered orders in 2024.

with customer_frequency as (
    select
        c.customer_id,
        c.city,
        count(distinct o.order_id) as delivered_orders
    from {{ ref('dim_customer') }} c
    left join {{ ref('fct_orders') }} o
        on c.customer_key = o.customer_key
        and o.order_status = 'delivered'
        and year(o.order_datetime) = 2024
    where c.is_current
    group by c.customer_id, c.city
),

city_summary as (
    select
        city,
        count(*) as total_customers,
        sum(delivered_orders) as total_orders,
        round(avg(delivered_orders), 2) as avg_orders
    from customer_frequency
    group by city
)

select
    dense_rank() over (
        order by avg_orders desc
    ) as city_rank,
    city,
    total_customers,
    total_orders,
    avg_orders
from city_summary
order by city_rank, city
