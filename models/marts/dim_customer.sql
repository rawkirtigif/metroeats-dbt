-- SCD Type 2 customer dimension built from snap_customers.
-- Half open date ranges: a row is valid where effective_date <= date < expiration_date.
-- That leaves no gap and no overlap between consecutive versions of one customer.
with versions as (
    select
        s.*,
        min(s.dbt_valid_from) over (partition by s.customer_id) as first_valid_from
    from {{ ref('snap_customers') }} as s
)

select
    cast(row_number() over (order by v.customer_id, v.dbt_valid_from) as integer) as customer_key,
    v.customer_id,
    v.first_name,
    v.last_name,
    v.full_name,
    coalesce(v.email, 'No email on file')                                         as email,   -- 20 customers have none (Milestone 2, Query 9)
    coalesce(v.phone, 'Unknown')                                                  as phone,
    v.city,
    v.state,
    v.zip,
    v.loyalty_tier,
    v.signup_date,
    cast(row_number() over (partition by v.customer_id order by v.dbt_valid_from) as integer) as version_number,
    -- Version 1 is backdated to the first order so earlier orders still find a customer row.
    case
        when v.dbt_valid_from = v.first_valid_from
            then least(coalesce(f.first_order_date, cast('{{ var("history_start_date") }}' as date)),
                       cast(v.dbt_valid_from as date))
        else cast(v.dbt_valid_from as date)
    end                                                                           as effective_date,
    coalesce(cast(v.dbt_valid_to as date), cast('9999-12-31' as date))            as expiration_date,
    case when v.dbt_valid_to is null then 'Y' else 'N' end                        as is_current
from versions as v
left join {{ ref('int_customer_first_order') }} as f
    on v.customer_id = f.customer_id
