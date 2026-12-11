-- SCD Type 2 restaurant dimension built from snap_restaurants (commission_rate, is_active).
with versions as (
    select
        s.*,
        min(s.dbt_valid_from) over (partition by s.restaurant_id) as first_valid_from
    from {{ ref('snap_restaurants') }} as s
)

select
    cast(row_number() over (order by v.restaurant_id, v.dbt_valid_from) as integer) as restaurant_key,
    v.restaurant_id,
    v.brand_name || case when v.location_number > 1
                         then ' #' || cast(v.location_number as varchar) else '' end as restaurant_name,
    v.brand_name,
    v.location_number,
    v.cuisine,
    v.city,
    v.state,
    v.zip,
    v.commission_rate,
    v.is_active,
    cast(row_number() over (partition by v.restaurant_id order by v.dbt_valid_from) as integer) as version_number,
    case
        when v.dbt_valid_from = v.first_valid_from
            then least(coalesce(f.first_order_date, cast('{{ var("history_start_date") }}' as date)),
                       cast(v.dbt_valid_from as date))
        else cast(v.dbt_valid_from as date)
    end                                                                             as effective_date,
    coalesce(cast(v.dbt_valid_to as date), cast('9999-12-31' as date))              as expiration_date,
    case when v.dbt_valid_to is null then 'Y' else 'N' end                          as is_current
from versions as v
left join {{ ref('int_restaurant_first_order') }} as f
    on v.restaurant_id = f.restaurant_id
