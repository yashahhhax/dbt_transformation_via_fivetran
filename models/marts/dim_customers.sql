select
    c.customer_id,
    c.customer_name,
    c.city,
    c.status
from {{ ref('stg_customers') }} c
