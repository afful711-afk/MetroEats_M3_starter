select
    cast(driver_id as integer) as driver_id,
    trim(driver_name) as driver_name,
    lower(trim(vehicle_type)) as vehicle_type,
    trim(region) as region,
    cast(hire_date as date) as hire_date,
    lower(trim(status)) as status
from {{ source('metroeats_raw', 'fp_drivers') }}
