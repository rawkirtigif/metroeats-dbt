-- Item dimension, SCD Type 1. The price actually charged lives on the fact (unit_price),
-- so overwriting base_price loses nothing a report needs.
select
    cast(row_number() over (order by item_id) as integer) as item_key,
    item_id,
    item_name,
    item_category,
    base_price,
    case
        when base_price < 8  then 'Low'
        when base_price < 15 then 'Mid'
        else 'High'
    end                                                   as price_band,
    (item_category = 'Drink')                             as is_beverage
from {{ ref('stg_metroeats__menu_items') }}
