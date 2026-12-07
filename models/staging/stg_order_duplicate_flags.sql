-- Identify exact duplicates using all original source attributes.
-- Preserve every record for reconciliation and investigation.

with duplicate_check as (
    select
        source_row_id,
        row_number() over (
            partition by
                order_id, order_datetime, customer_id,
                customer_name, customer_email, customer_city,
                customer_zip, customer_state, restaurant_id,
                restaurant_name, restaurant_cuisine, driver_id,
                item_id, item_name, item_category, unit_price,
                quantity, line_total, discount, tip,
                payment_method, order_status
            order by source_row_id
        ) as duplicate_sequence
    from {{ source('metroeats_raw', 'fp_orders') }}
)

select
    *,
    duplicate_sequence > 1 as is_duplicate_record
from duplicate_check
