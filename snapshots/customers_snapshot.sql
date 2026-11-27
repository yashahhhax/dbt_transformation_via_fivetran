-- SCD Type 2 history of customers: run `dbt snapshot` after each sync
{% snapshot customers_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='customer_id',
        strategy='timestamp',
        updated_at='updated_at',
        invalidate_hard_deletes=true
    )
}}

select * from {{ ref('stg_customers') }}

{% endsnapshot %}
