-- Staging: one row per customer. Source for the SCD Type 2 customer snapshot.
select
    cast(customer_id as integer)                    as customer_id,
    trim(first_name)                                as first_name,
    trim(last_name)                                 as last_name,
    trim(first_name) || ' ' || trim(last_name)      as full_name,
    lower(trim(email))                              as email,
    nullif(trim(phone), '')                         as phone,       -- 41 customers have no phone
    cast(zip as varchar(10))                        as zip,         -- varchar so 02108 keeps its leading zero
    trim(city)                                      as city,
    upper(trim(state))                              as state,
    trim(loyalty_tier)                              as loyalty_tier,
    cast(signup_date as date)                       as signup_date
from {{ source('fp_raw', 'customers') }}
