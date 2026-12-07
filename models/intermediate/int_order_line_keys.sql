-- Generate traceable order-line identifiers.
-- Preserve repeated items and potential duplicate records.

with numbered_lines as (
    select
        *,
        row_number() over (
            partition by order_id
            order by source_row_id
        ) as line_number
    from {{ ref('int_order_lines') }}
)

select
    *,
    concat(order_id, '-', line_number) as order_line_key
from numbered_lines
