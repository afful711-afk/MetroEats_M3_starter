select
    md5(cast(driver_id as varchar)) as driver_key,
    driver_id,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    status
from {{ ref('stg_drivers') }}
