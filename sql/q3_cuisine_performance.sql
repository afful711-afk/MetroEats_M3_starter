-- Q3: Month-over-month performance by restaurant cuisine.
-- Use the recorded order restaurant, not the catalog restaurant.

with months as (
    select distinct month_number, month_name
    from {{ ref('dim_date') }}
    where year_number = 2024
),

cuisines as (
    select distinct cuisine
    from {{ ref('dim_restaurant') }}
),

monthly_sales as (
    select
        r.cuisine,
        d.month_number,
        sum(f.gross_ordered_value) as gross_value
    from {{ ref('fct_order_lines') }} f
    join {{ ref('dim_restaurant') }} r
        on f.restaurant_key = r.restaurant_key
    join {{ ref('dim_date') }} d
        on f.date_key = d.date_key
    where f.order_status = 'delivered'
        and d.year_number = 2024
    group by r.cuisine, d.month_number
),

monthly_summary as (
    select
        c.cuisine,
        m.month_number,
        m.month_name,
        coalesce(s.gross_value, 0) as monthly_value
    from cuisines c
    cross join months m
    left join monthly_sales s
        on c.cuisine = s.cuisine
        and m.month_number = s.month_number
),

comparison as (
    select
        *,
        lag(monthly_value) over (
            partition by cuisine
            order by month_number
        ) as previous_month_value
    from monthly_summary
)

select
    cuisine,
    month_name,
    monthly_value,
    previous_month_value,
    monthly_value - previous_month_value as value_change,
    round(
        100.0 * (monthly_value - previous_month_value)
        / nullif(previous_month_value, 0), 2
    ) as growth_pct
from comparison
where previous_month_value is not null
order by abs(monthly_value - previous_month_value) desc,
    cuisine, month_number
