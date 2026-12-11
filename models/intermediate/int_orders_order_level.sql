-- Intermediate: collapses order lines to one row per order.
-- Why this exists: tip is an order level value that the export repeats on every
-- line (and leaves NULL on all lines of 460 orders). Summing it at line grain
-- overstates tips, so the true order tip is rebuilt here once and allocated back
-- to lines in int_order_lines.
-- Order level attributes never disagree across lines (checked in Milestone 1),
-- so max() is only a way to pick the single value.
select
    order_id,
    min(order_datetime)                    as order_datetime,
    max(customer_id)                       as customer_id,
    max(restaurant_id)                     as restaurant_id,
    max(driver_id)                         as driver_id,
    max(payment_method)                    as payment_method,
    max(order_status)                      as order_status,
    count(*)                               as line_count,
    sum(line_total)                        as order_gross_amount,
    coalesce(max(tip), 0)                  as order_tip_amount,
    (count(tip) = 0)                       as is_tip_missing
from {{ ref('stg_metroeats__orders') }}
group by order_id
