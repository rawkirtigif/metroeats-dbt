-- Intermediate: the line level shape the fact table needs. This is where the
-- real reshaping happens, so the fact itself can stay a thin set of joins.
--   * line_number: the export has no line key ((order_id, item_id) repeats 23 times),
--     so it is derived from file order.
--   * discount: NULL on 782 lines, treated as no discount.
--   * tip: the order tip is spread over its lines in proportion to line_total, so the
--     allocated tips add back to the order tip exactly.
--   * tip NULL on every line of 460 orders: allocated as 0 so SUM works, but is_tip_missing is
--     kept so an average can leave those orders out. A missing tip is not a zero tip
--     (Milestone 2, Query 3: treating it as zero cuts the average by 16 to 20%).
--   * quantity 99: 62 lines carry 99 as a quantity. They are flagged, not deleted.
select
    l.order_id,
    row_number() over (partition by l.order_id order by l.src_row_number)  as line_number,
    o.order_datetime,
    l.order_date,
    l.customer_id,
    l.restaurant_id,
    l.driver_id,
    l.item_id,
    o.payment_method,
    o.order_status,
    l.quantity,
    l.unit_price,
    l.line_total                                                           as gross_line_amount,
    coalesce(l.discount, 0)                                                as discount_amount,
    l.line_total - coalesce(l.discount, 0)                                 as net_line_amount,
    case
        when o.order_gross_amount > 0
            then o.order_tip_amount * l.line_total / o.order_gross_amount
        else o.order_tip_amount / o.line_count
    end                                                                    as tip_allocated_amount,
    o.order_tip_amount,
    (l.quantity = 99)                                                      as is_quantity_outlier,
    o.is_tip_missing,
    (l.discount is null)                                                   as is_discount_missing
from {{ ref('stg_metroeats__orders') }} as l
inner join {{ ref('int_orders_order_level') }} as o
    on l.order_id = o.order_id
