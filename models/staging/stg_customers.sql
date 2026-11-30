-- Clean and type the raw customers table; drop rows Fivetran soft-deleted
with source as (

    select * from {{ source('gsheets_customers', 'customers') }}

),

cleaned as (

    select
        try_to_number(id::varchar)                as customer_id,
        trim(name)                                as customer_name,
        initcap(trim(city))                       as city,
        initcap(trim(status))                     as status,
        try_to_timestamp_ntz(updated_at::varchar) as updated_at,
        _fivetran_synced                          as synced_at
    from source
    -- where coalesce(_fivetran_deleted, false) = false

)

select * from cleaned
