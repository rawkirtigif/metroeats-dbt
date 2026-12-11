-- Puts the raw tables back exactly as delivered. Does not touch the snapshot tables:
-- the history dbt recorded stays, which is the point of a snapshot. To start the demo
-- over completely, also run:  drop schema fp_snapshots cascade;  then dbt snapshot again.
update fp_raw.customers   set loyalty_tier   = 'Bronze' where customer_id   = 12;
update fp_raw.restaurants set commission_rate = 0.15    where restaurant_id = 2;
delete from fp_raw.orders where order_id = 900001;
