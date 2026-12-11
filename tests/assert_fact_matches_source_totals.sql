-- Business rule: the fact must keep exactly the lines and the gross dollars of the cleaned export
-- (5,008 lines once the 3 duplicate lines are removed in staging).
-- A join that fans out (a duplicated dimension version) or drops rows (a point in time miss
-- on an inner join) moves one of these two numbers, so both are compared to staging.
with fact as (
    select count(*) as line_count, sum(gross_line_amount) as gross_amount
    from {{ ref('fct_order_lines') }}
),

source as (
    select count(*) as line_count, sum(line_total) as gross_amount
    from {{ ref('stg_metroeats__orders') }}
)

select f.line_count as fact_lines, s.line_count as source_lines,
       f.gross_amount as fact_gross, s.gross_amount as source_gross
from fact as f
cross join source as s
where f.line_count <> s.line_count
   or f.gross_amount <> s.gross_amount
