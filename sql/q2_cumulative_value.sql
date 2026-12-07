-- Q2: Monthly and cumulative gross ordered value.
-- Compare values with and without quantity outliers.

with monthly_summary as (
    select
        d.month_number,
        d.month_name,
        sum(f.gross_ordered_value) as reported_value,
        sum(
            case when not f.is_unusual_quantity
                then f.gross_ordered_value
                else 0
            end
        ) as adjusted_value

    from {{ ref('fct_order_lines') }} f

    join {{ ref('dim_date') }} d
        on f.date_key = d.date_key

    where f.order_status = 'delivered'
        and d.year_number = 2024

    group by d.month_number, d.month_name
)

select
    month_name,
    round(reported_value, 2) as reported_value,
    round(adjusted_value, 2) as adjusted_value,

    round(
        100.0 * (reported_value - adjusted_value)
        / nullif(reported_value, 0), 2
    ) as outlier_pct,

    sum(reported_value) over (
        order by month_number
        rows between unbounded preceding and current row
    ) as cumulative_reported,

    sum(adjusted_value) over (
        order by month_number
        rows between unbounded preceding and current row
    ) as cumulative_adjusted

from monthly_summary
order by month_number
