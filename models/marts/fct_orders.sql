-- Order-level fact table enriched with customer attributes
select
    o.order_id,
    o.order_date,
    o.customer_id,
    c.customer_name,
    c.city,
    o.product,
    o.quantity,
    o.amount,
    round(o.amount / nullif(o.quantity, 0), 2) as unit_price
from {{ ref('stg_orders') }} o
left join {{ ref('stg_customers') }} c
    on o.customer_id = c.customer_id
