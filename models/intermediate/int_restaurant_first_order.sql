-- Intermediate: first order date per restaurant, used to backdate its first SCD version
-- for the same reason as int_customer_first_order.
select
    restaurant_id,
    cast(min(order_datetime) as date) as first_order_date
from {{ ref('stg_metroeats__orders') }}
group by restaurant_id
