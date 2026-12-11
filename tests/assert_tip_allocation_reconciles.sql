-- Business rule: tips allocated to lines must add back to the order tip.
-- The raw export repeats the tip on every line, so a plain SUM(tip) is wrong by 93%
-- (Milestone 1, Observation 2). Allocation is the fix, and this test proves it did not leak.
-- Returns one row per order whose allocated tips differ from the real tip by more than half a cent.
select
    f.order_id,
    sum(f.tip_allocated_amount)   as allocated_tip,
    max(l.order_tip_amount)       as order_tip
from {{ ref('fct_order_lines') }} as f
inner join {{ ref('int_order_lines') }} as l
    on f.order_id = l.order_id and f.line_number = l.line_number
group by f.order_id
having abs(sum(f.tip_allocated_amount) - max(l.order_tip_amount)) > 0.005
