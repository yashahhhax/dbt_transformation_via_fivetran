-- Customer dimension with lifetime order metrics
with order_stats as (

    select
        customer_id,
        count(*)          as total_orders,
        sum(amount)       as lifetime_value,
        min(order_date)   as first_order_date,
        max(order_date)   as last_order_date
    from {{ ref('stg_orders') }}
    group by customer_id

)

select
    c.customer_id,
    c.customer_name,
    c.city,
    c.status,
    coalesce(s.total_orders, 0)     as total_orders,
    coalesce(s.lifetime_value, 0)   as lifetime_value,
    s.first_order_date,
    s.last_order_date,
    case
        when coalesce(s.lifetime_value, 0) >= 50000 then 'High'
        when coalesce(s.lifetime_value, 0) >= 5000  then 'Medium'
        else 'Low'
    end                             as customer_segment
from {{ ref('stg_customers') }} c
left join order_stats s
    on c.customer_id = s.customer_id
