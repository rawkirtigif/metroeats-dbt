-- Intermediate: first order date per customer.
-- The first SCD version of a customer is backdated to this date. Using signup_date
-- instead would leave 122 of 200 customers with orders that happen before any
-- dimension row exists (Milestone 1, Evolution Note prediction), and the
-- point in time join in fct_order_lines would find no customer for those lines.
select
    customer_id,
    cast(min(order_datetime) as date) as first_order_date
from {{ ref('stg_metroeats__orders') }}
group by customer_id
