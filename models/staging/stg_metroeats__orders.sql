-- Staging: one row per raw order line. Cleans, renames and casts only.
-- The customer, restaurant and item attributes repeated on every raw line
-- (name, email, city, cuisine, item name...) are dropped here on purpose.
-- They are conformed from their own tables, so the repeated copies can never
-- disagree with the dimensions (order 100089 shows what happens when they do).
-- Duplicate lines are dropped here, after cleaning. Orders 101459 and 102579 each have a line
-- that repeats the one above it exactly (removed in Milestone 1, worth $6.99 of Salads revenue in
-- Milestone 2). Order 101898 has a third pair that differs only in "Drink" vs "drink", which the
-- exact match in Milestone 1 missed. Deduplicating on cleaned values catches all three.
with cleaned as (
    select
        cast(order_id as integer)                       as order_id,
        cast(src_row_number as integer)                 as src_row_number,
        cast(order_datetime as timestamp)               as order_datetime,
        cast(cast(order_datetime as timestamp) as date) as order_date,
        cast(customer_id as integer)                    as customer_id,
        cast(restaurant_id as integer)                  as restaurant_id,
        cast(driver_id as integer)                      as driver_id,
        cast(item_id as integer)                        as item_id,
        cast(unit_price as decimal(10, 2))              as unit_price,
        cast(quantity as integer)                       as quantity,
        cast(line_total as decimal(12, 2))              as line_total,
        cast(discount as decimal(10, 2))                as discount,   -- 782 NULLs kept here, handled in int_order_lines
        cast(tip as decimal(10, 2))                     as tip,        -- order level value repeated per line, NULL on 460 whole orders
        -- 3 spellings of 3 payment methods collapse to 3 labels
        case lower(trim(payment_method))
            when 'card'      then 'Card'
            when 'paypal'    then 'PayPal'
            when 'apple_pay' then 'Apple Pay'
            else 'Unknown'
        end                                             as payment_method,
        -- Delivered / DELIVERED / delivered and the same for Cancelled
        case lower(trim(order_status))
            when 'delivered' then 'Delivered'
            when 'cancelled' then 'Cancelled'
            else 'Unknown'
        end                                             as order_status,
        lower(trim(item_category))                  as item_category_clean
    from {{ source('fp_raw', 'orders') }}
)

select * exclude (item_category_clean)
from cleaned
qualify row_number() over (
    partition by order_id, order_datetime, customer_id, restaurant_id, driver_id, item_id,
                 item_category_clean, unit_price, quantity, line_total, discount, tip,
                 payment_method, order_status
    order by src_row_number
) = 1
