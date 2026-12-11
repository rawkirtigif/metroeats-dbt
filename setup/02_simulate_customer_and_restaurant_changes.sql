-- Demo of SCD Type 2. The MetroEats export is a single snapshot, so it contains no real tier or
-- commission changes. This script makes two on purpose, then you rerun dbt snapshot and dbt run
-- and watch new dimension versions appear.
--
--   Cole Kim (customer 12, Boston, 28 orders) is upgraded Bronze to Silver
--   Sakura House (restaurant 2, Austin) has its commission rate moved from 0.15 to 0.18
--   Two new delivered lines are added for Cole Kim at Sakura House, dated now
--
-- Run from the database that holds the FP_RAW schema.
-- Order of operations:  dbt snapshot  ->  (run this file)  ->  dbt snapshot  ->  dbt run

update fp_raw.customers   set loyalty_tier   = 'Silver' where customer_id   = 12;
update fp_raw.restaurants set commission_rate = 0.18    where restaurant_id = 2;

insert into fp_raw.orders (
    src_row_number, order_id, order_datetime, customer_id, customer_name, customer_email, customer_city,
    customer_zip, customer_state, restaurant_id, restaurant_name, restaurant_cuisine, driver_id, item_id,
    item_name, item_category, unit_price, quantity, line_total, discount, tip, payment_method, order_status
)
select
    (select max(src_row_number) from fp_raw.orders) + row_number() over (order by m.item_id),
    900001,
    -- UTC on purpose: dbt stamps snapshot versions in UTC, so a local time can land on the
    -- previous day and attach this order to the old version.
    convert_timezone('UTC', current_timestamp())::timestamp_ntz,
    c.customer_id, c.first_name || ' ' || c.last_name, c.email, c.city, c.zip, c.state,
    r.restaurant_id, r.restaurant_name, r.cuisine,
    2,
    m.item_id, m.item_name, m.item_category, m.base_price,
    2, m.base_price * 2, 0, 3.00, 'card', 'Delivered'
from fp_raw.customers   as c
cross join fp_raw.restaurants as r
inner join fp_raw.menu_items  as m on m.item_id in (61, 62)
where c.customer_id = 12
  and r.restaurant_id = 2;
