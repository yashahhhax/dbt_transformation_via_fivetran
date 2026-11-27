-- Clean and type the raw orders table; drop rows Fivetran soft-deleted
with source as (

    select * from {{ source('gsheets_orders', 'orders') }}

),

cleaned as (

    select
        try_to_number(order_id::varchar)        as order_id,
        try_to_number(customer_id::varchar)     as customer_id,
        trim(product)                           as product,
        try_to_number(quantity::varchar)        as quantity,
        try_to_number(amount::varchar, 12, 2)   as amount,
        try_to_date(order_date::varchar)        as order_date,
        _fivetran_synced                        as synced_at
    from source
    where coalesce(_fivetran_deleted, false) = false

)

select * from cleaned
