-- Business rule: a line can be discounted, but it cannot be paid for at a negative price
-- or more than its list total. discount is NULL on 782 lines and was set to 0 in int_order_lines;
-- if that default ever turned into a wrong sign, net revenue would silently move.
select order_id, line_number, gross_line_amount, discount_amount, net_line_amount
from {{ ref('fct_order_lines') }}
where net_line_amount <= 0
   or net_line_amount > gross_line_amount
