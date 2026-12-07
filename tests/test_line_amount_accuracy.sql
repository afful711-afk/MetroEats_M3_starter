-- Verify that gross value equals quantity multiplied by unit price.
select *
from {{ ref('fct_order_lines') }}
where abs(gross_ordered_value - quantity * unit_price) > 0.01
