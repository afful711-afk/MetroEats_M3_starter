-- Grain: one row per distinct order.
-- Tips are stored once per order.

with customer_versions as (
    select
        *,
        row_number() over (
            partition by customer_id
            order by effective_date, customer_key
        ) as version_number
    from {{ ref('dim_customer') }}
)

select
    md5(cast(o.order_id as varchar)) as order_key,
    o.order_id,
    o.order_datetime,
    c.customer_key,
    r.restaurant_key,
    d.driver_key,
    dt.date_key,
    o.payment_method,
    o.order_status,
    o.tip,
    o.order_line_count,
    o.gross_ordered_value,
    o.unusual_quantity_count,
    1 as order_count,
    coalesce(
        o.order_datetime < c.effective_date,
        false
    ) as is_baseline_customer_attribution

from {{ ref('int_order_headers') }} o

left join customer_versions c
    on o.customer_id = c.customer_id
    and (
        (
            o.order_datetime >= c.effective_date
            and (
                o.order_datetime < c.expiration_date
                or c.expiration_date is null
            )
        )
        or (
            c.version_number = 1
            and o.order_datetime < c.effective_date
        )
    )

left join {{ ref('dim_restaurant') }} r
    on o.restaurant_id = r.restaurant_id

left join {{ ref('dim_driver') }} d
    on o.driver_id = d.driver_id

left join {{ ref('dim_date') }} dt
    on cast(o.order_datetime as date) = dt.full_date
