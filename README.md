# MetroEats dbt pipeline (ALY6600 Final Project, Milestone 3)

Star schema for MetroEats food delivery orders, built with dbt on Snowflake.

**Grain:** one row per order line item (`fct_order_lines`, 5,011 rows from 2,600 orders).

## Lineage
```
fp_raw (5 tables) -> staging (5 views) -> intermediate (4 views) -> marts (7 tables)
                                       -> snapshots (2, SCD Type 2) -> dim_customer, dim_restaurant
```

| Layer | Models | Materialization | Schema |
|---|---|---|---|
| staging | stg_metroeats__orders, __customers, __restaurants, __menu_items, __drivers | view | FP_STAGING |
| intermediate | int_orders_order_level, int_order_lines, int_customer_first_order, int_restaurant_first_order | view | FP_INTERMEDIATE |
| snapshots | snap_customers, snap_restaurants (check strategy) | snapshot | FP_SNAPSHOTS |
| marts | fct_order_lines, dim_customer, dim_restaurant, dim_item, dim_driver, dim_date, dim_order_profile | table | FP_MARTS |

## Data problems the pipeline handles
- 10 spellings of order status and payment method, 15 spellings of 5 item categories: fixed in staging, guarded by accepted_values tests.
- Tip repeated on every line of an order (a plain SUM overstates it by 93%): rebuilt once per order and allocated to lines, proven by `assert_tip_allocation_reconciles`.
- No line key in the export: `line_number` derived from file order.
- 782 NULL discounts: treated as 0 and flagged.
- 62 lines with quantity 99 (46.8% of gross sales): flagged `is_quantity_outlier`, warned on every run, not deleted.
- 122 of 200 customers ordered before their signup date: version 1 of each Type 2 dimension is backdated to the first order.

## Tests
64 tests: 16 unique, 26 not_null, 8 accepted_values, 10 relationships, 4 custom SQL. Each is annotated in the .yml files with what breaks downstream if it fails.
Expected result: 63 pass, 1 warn (quantity 99), 0 errors.

## Run
1. Raw tables must exist in `ALY6600_DB.FP_RAW` (built in Milestone 1; `orders` includes `src_row_number`).
2. Copy `profiles.yml.example` to `~/.dbt/profiles.yml` and fill in your Snowflake details.
3. `dbt build`

## SCD Type 2 demo
`setup/02_simulate_customer_and_restaurant_changes.sql` upgrades Cole Kim (customer 12) from Bronze to Silver, raises Sakura House (restaurant 2) from 0.15 to 0.18 commission and adds one new order.
Run it in Snowflake, then `dbt snapshot` and `dbt run`. `setup/03_reset_simulation.sql` puts the raw data back.

`setup/load_raw_duckdb.py` loads the CSVs into a local DuckDB file, which was only used to test the project before running it on Snowflake.
