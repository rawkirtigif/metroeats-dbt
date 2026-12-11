-- Fact: one row per order line item (order_id + line_number).
-- Thin on purpose. Cleaning is in staging, reshaping is in int_order_lines, so this
-- model is only key lookups. Customer and restaurant are matched point in time:
-- the dimension version that was valid on the order date, not today's version.
select
    -- degenerate dimensions
    cast(l.order_id as integer)                                          as order_id,
    cast(l.line_number as integer)                                       as line_number,
    cast(l.order_id as varchar) || '-' || lpad(cast(l.line_number as varchar), 2, '0') as order_line_id,
    l.order_datetime                                                     as order_timestamp,
    -- foreign keys
    d.date_key                                                           as order_date_key,
    c.customer_key,
    r.restaurant_key,
    i.item_key,
    dr.driver_key,
    p.order_profile_key,
    -- measures
    cast(l.quantity as integer)                                          as quantity,
    cast(l.unit_price as decimal(10, 2))                                 as unit_price,
    cast(l.gross_line_amount as decimal(12, 2))                          as gross_line_amount,
    cast(l.discount_amount as decimal(12, 2))                            as discount_amount,
    cast(l.net_line_amount as decimal(12, 2))                            as net_line_amount,
    cast(l.tip_allocated_amount as decimal(12, 4))                       as tip_allocated_amount,
    cast(l.net_line_amount * r.commission_rate as decimal(12, 4))        as commission_amount,
    -- flags
    l.is_quantity_outlier,
    l.is_discount_missing,
    l.is_tip_missing
from {{ ref('int_order_lines') }} as l
left join {{ ref('dim_date') }} as d
    on d.full_date = l.order_date
left join {{ ref('dim_customer') }} as c
    on  c.customer_id = l.customer_id
    and l.order_date >= c.effective_date
    and l.order_date <  c.expiration_date
left join {{ ref('dim_restaurant') }} as r
    on  r.restaurant_id = l.restaurant_id
    and l.order_date >= r.effective_date
    and l.order_date <  r.expiration_date
left join {{ ref('dim_item') }} as i
    on i.item_id = l.item_id
left join {{ ref('dim_driver') }} as dr
    on dr.driver_id = l.driver_id
left join {{ ref('dim_order_profile') }} as p
    on  p.payment_method = l.payment_method
    and p.order_status   = l.order_status
