-- Staging: one row per menu item.
-- menu_items.restaurant_id is deliberately not carried forward. It disagrees with
-- the restaurant on the order for 97.4% of lines (Milestone 1, Observation 3),
-- so the item dimension has no restaurant and sales are attributed to restaurants
-- through the order only.
select
    cast(item_id as integer)                        as item_id,
    trim(item_name)                                 as item_name,
    {{ title_case("item_category") }}             as item_category,   -- 15 spellings of 5 categories
    cast(base_price as decimal(10, 2))              as base_price
from {{ source('fp_raw', 'menu_items') }}
