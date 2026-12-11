-- Driver dimension, SCD Type 1 (current fleet reporting; status is overwritten).
select
    cast(row_number() over (order by driver_id) as integer) as driver_key,
    driver_id,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    cast(extract(year from hire_date) as integer)            as hire_year,
    status
from {{ ref('stg_metroeats__drivers') }}
