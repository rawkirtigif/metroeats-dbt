"""Load the five MetroEats CSVs into a local DuckDB file as schema fp_raw.
Types are inferred from the files (ZIPs stay VARCHAR so 02108 keeps its zero), like the typed raw tables in Milestone 1.
Used only for the local check of this project. On Snowflake the raw tables are
the FP_RAW tables built in Milestone 1.
Usage: python setup/load_raw_duckdb.py <folder with fp_*.csv> metroeats.duckdb
"""
import sys, duckdb

folder, db = sys.argv[1], sys.argv[2]
con = duckdb.connect(db)
con.execute("drop schema if exists fp_raw cascade")
con.execute("create schema fp_raw")
types = {"orders": "{'customer_zip': 'VARCHAR'}", "customers": "{'zip': 'VARCHAR'}", "restaurants": "{'zip': 'VARCHAR'}",
         "menu_items": "{}", "drivers": "{}"}
for t in ["orders", "customers", "restaurants", "menu_items", "drivers"]:
    path = f"{folder}/fp_{t}.csv"
    extra = "row_number() over () as src_row_number, " if t == "orders" else ""
    # src_row_number mirrors METADATA$FILE_ROW_NUMBER used in the Snowflake load
    con.execute(f"create table fp_raw.{t} as select {extra}* from read_csv('{path}', header=true, types={types[t]})")
    print(t, con.execute(f"select count(*) from fp_raw.{t}").fetchone()[0])
