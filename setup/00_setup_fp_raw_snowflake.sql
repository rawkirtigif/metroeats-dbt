-- ALY6600 Final Project | Kirti Rawat
-- Rebuilds ALY6600_DB.FP_RAW from the five MetroEats CSVs in final_project.zip.
-- Run this in a Snowsight worksheet BEFORE dbt build.
--
-- STEP 1: run section A
-- STEP 2: upload the 5 CSVs to the stage in Snowsight:
--         Data > Databases > ALY6600_DB > FP_RAW > Stages > FP_STAGE > "+ Files"
--         (fp_orders.csv, fp_customers.csv, fp_restaurants.csv, fp_menu_items.csv, fp_drivers.csv)
-- STEP 3: run sections B, C and D

-- ============================== A. database, schema, file format, stage
use role accountadmin;
use warehouse compute_wh;

create database if not exists aly6600_db;
create schema if not exists aly6600_db.fp_raw;
use schema aly6600_db.fp_raw;

create or replace file format fp_csv
    type = csv
    skip_header = 1
    field_optionally_enclosed_by = '"'
    empty_field_as_null = true
    null_if = ('');

create or replace stage fp_stage file_format = fp_csv;

-- ============================== B. check the upload (expect 5 files)
list @fp_stage;

-- ============================== C. typed raw tables + load
-- ZIPs are varchar so 02108 keeps its leading zero.
-- orders gets src_row_number from the file row, because the export has no line key.
create or replace table orders (
    src_row_number      integer,
    order_id            integer,
    order_datetime      timestamp_ntz,
    customer_id         integer,
    customer_name       varchar,
    customer_email      varchar,
    customer_city       varchar,
    customer_zip        varchar,
    customer_state      varchar,
    restaurant_id       integer,
    restaurant_name     varchar,
    restaurant_cuisine  varchar,
    driver_id           integer,
    item_id             integer,
    item_name           varchar,
    item_category       varchar,
    unit_price          number(10,2),
    quantity            integer,
    line_total          number(12,2),
    discount            number(10,2),
    tip                 number(10,2),
    payment_method      varchar,
    order_status        varchar
);

copy into orders
from (
    select metadata$file_row_number,
           $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11,
           $12, $13, $14, $15, $16, $17, $18, $19, $20, $21, $22
    from @fp_stage
)
pattern = '.*fp_orders[.]csv.*'
file_format = (format_name = fp_csv);

create or replace table customers (
    customer_id   integer,
    first_name    varchar,
    last_name     varchar,
    email         varchar,
    phone         varchar,
    zip           varchar,
    city          varchar,
    state         varchar,
    loyalty_tier  varchar,
    signup_date   date
);
copy into customers from @fp_stage pattern = '.*fp_customers[.]csv.*' file_format = (format_name = fp_csv);

create or replace table restaurants (
    restaurant_id    integer,
    restaurant_name  varchar,
    cuisine          varchar,
    zip              varchar,
    city             varchar,
    state            varchar,
    commission_rate  number(5,4),
    is_active        integer
);
copy into restaurants from @fp_stage pattern = '.*fp_restaurants[.]csv.*' file_format = (format_name = fp_csv);

create or replace table menu_items (
    item_id        integer,
    restaurant_id  integer,
    item_name      varchar,
    item_category  varchar,
    base_price     number(10,2)
);
copy into menu_items from @fp_stage pattern = '.*fp_menu_items[.]csv.*' file_format = (format_name = fp_csv);

create or replace table drivers (
    driver_id     integer,
    driver_name   varchar,
    vehicle_type  varchar,
    region        varchar,
    hire_date     date,
    status        varchar
);
copy into drivers from @fp_stage pattern = '.*fp_drivers[.]csv.*' file_format = (format_name = fp_csv);

-- ============================== D. verify (expect 5011, 200, 42, 150, 30)
select 'orders' as table_name, count(*) as row_count from orders
union all select 'customers',   count(*) from customers
union all select 'restaurants', count(*) from restaurants
union all select 'menu_items',  count(*) from menu_items
union all select 'drivers',     count(*) from drivers;

-- expect 5011 lines, 2600 orders, 182668.14 gross
select count(*), count(distinct order_id), sum(line_total) from orders;
