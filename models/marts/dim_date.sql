-- Continuous calendar covering the transaction period.

with date_bounds as (
    select
        min(cast(order_datetime as date)) as start_date,
        max(cast(order_datetime as date)) as end_date
    from {{ ref('stg_orders') }}
),

calendar as (
    select cast(unnest(generate_series(
        start_date,
        end_date,
        interval '1 day'
    )) as date) as full_date
    from date_bounds
)

select
    cast(strftime(full_date, '%Y%m%d') as integer) as date_key,
    full_date,
    year(full_date) as year_number,
    quarter(full_date) as quarter_number,
    month(full_date) as month_number,
    strftime(full_date, '%B') as month_name,
    day(full_date) as day_number,
    strftime(full_date, '%A') as day_name,
    dayofweek(full_date) in (0, 6) as is_weekend
from calendar
