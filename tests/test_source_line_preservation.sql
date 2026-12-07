-- Ensure no original order lines are lost during transformation.
select source_row_id
from {{ ref('stg_orders') }}
except
select source_row_id
from {{ ref('fct_order_lines') }}
