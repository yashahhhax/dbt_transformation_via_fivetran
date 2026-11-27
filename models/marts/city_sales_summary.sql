-- Sales aggregated by city
select
    city,
    count(distinct customer_id)   as customers,
    count(order_id)               as orders,
    sum(amount)                   as total_sales,
    round(avg(amount), 2)         as avg_order_value
from {{ ref('fct_orders') }}
group by city
order by total_sales desc
