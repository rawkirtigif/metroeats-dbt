-- Staging: one row per restaurant location. Source for the restaurant snapshot.
with cleaned as (
    select
        cast(restaurant_id as integer)              as restaurant_id,
        trim(restaurant_name)                       as restaurant_name_raw,
        -- "Sakura House #3" -> brand "Sakura House", location 3. No "#" means location 1.
        trim(split_part(restaurant_name, '#', 1))   as brand_raw,
        case
            when restaurant_name like '%#%'
                then cast(trim(split_part(restaurant_name, '#', 2)) as integer)
            else 1
        end                                         as location_number,
        case when upper(trim(cuisine)) = 'BBQ' then 'BBQ'
             else {{ title_case("cuisine") }}
        end                                         as cuisine,
        cast(zip as varchar(10))                    as zip,
        trim(city)                                  as city,
        upper(trim(state))                          as state,
        cast(commission_rate as decimal(5, 4))      as commission_rate,
        cast(is_active as integer)                  as is_active_flag
    from {{ source('fp_raw', 'restaurants') }}
)

select
    restaurant_id,
    restaurant_name_raw,
    -- Two rows differ from their brand only by casing ("SAKURA HOUSE", "nonna's kitchen").
    -- Use the mixed case spelling of the brand for every row that shares it.
    first_value(brand_raw) over (
        partition by lower(brand_raw)
        order by case when brand_raw = lower(brand_raw) or brand_raw = upper(brand_raw) then 1 else 0 end,
                 restaurant_id
    )                                               as brand_name,
    location_number,
    cuisine,
    zip,
    city,
    state,
    commission_rate,
    (is_active_flag = 1)                            as is_active
from cleaned
