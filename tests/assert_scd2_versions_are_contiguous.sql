-- Business rule: the Type 2 versions of one customer or restaurant must touch end to end,
-- with no gap and no overlap, and exactly one version must be current.
-- A gap leaves orders on those dates with no customer or restaurant key. An overlap lets the
-- point in time join match two versions and duplicates the order line.
with all_versions as (
    select 'customer' as dim_name, customer_id as natural_id, effective_date, expiration_date, is_current
    from {{ ref('dim_customer') }}
    union all
    select 'restaurant', restaurant_id, effective_date, expiration_date, is_current
    from {{ ref('dim_restaurant') }}
),

ordered as (
    select
        dim_name, natural_id, effective_date, expiration_date, is_current,
        lead(effective_date) over (partition by dim_name, natural_id order by effective_date) as next_effective_date
    from all_versions
)

select dim_name, natural_id, effective_date, expiration_date, next_effective_date
from ordered
where next_effective_date is not null
  and expiration_date <> next_effective_date

union all

select dim_name, natural_id, null, null, null
from all_versions
group by dim_name, natural_id
having sum(case when is_current = 'Y' then 1 else 0 end) <> 1
