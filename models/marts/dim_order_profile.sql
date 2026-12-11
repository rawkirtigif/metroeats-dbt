-- Junk dimension: payment method x order status. 3 x 2 = 6 rows replaces two low
-- cardinality text columns on a 5,011 row fact.
with payment as (
    select 'Card' as payment_method, 'Card' as payment_type
    union all select 'PayPal',    'Digital wallet'
    union all select 'Apple Pay', 'Digital wallet'
),

status as (
    select 'Delivered' as order_status
    union all select 'Cancelled'
)

select
    cast(row_number() over (order by p.payment_method, s.order_status) as integer) as order_profile_key,
    p.payment_method,
    p.payment_type,
    s.order_status,
    (s.order_status = 'Cancelled')                                                 as is_cancelled,
    (s.order_status = 'Delivered')                                                 as is_delivered,
    p.payment_method || ' / ' || s.order_status                                    as profile_label
from payment as p
cross join status as s
