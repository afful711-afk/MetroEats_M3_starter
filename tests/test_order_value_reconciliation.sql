-- Confirm that order-level totals match the individual order lines.
with line_totals as (
    select
        order_id,
        sum(gross_ordered_value) as line_value,
        count(*) as line_count
    from {{ ref('fct_order_lines') }}
    group by order_id
)
select o.order_id
from {{ ref('fct_orders') }} o
full outer join line_totals l
    on o.order_id = l.order_id
where o.order_id is null
   or l.order_id is null
   or o.gross_ordered_value is distinct from l.line_value
   or o.order_line_count is distinct from l.line_count
