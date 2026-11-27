# Fivetran + dbt Core Demo

Transforms the Google Sheets data that Fivetran loads into Snowflake.

```
Google Sheets --(Fivetran)--> GSHEETS_CUSTOMERS.CUSTOMERS / GSHEETS_ORDERS.ORDERS
                                   |
                          dbt staging (views, STAGING schema)
                          stg_customers, stg_orders
                                   |
                          dbt marts (tables, MARTS schema)
                          fct_orders, dim_customers, city_sales_summary
                                   |
                          dbt snapshot (SNAPSHOTS schema)
                          customers_snapshot  (SCD Type 2)
```

## 1. Set your source schema and table names
In `dbt_project.yml`, set `customers_schema` and `orders_schema` to the
destination schema names you gave each Fivetran connector. If Fivetran
named the tables differently (it uses the table name you chose in the
connector setup), update the `tables:` names in `models/staging/sources.yml`.

## 2. Run locally (optional)
```bash
pip install dbt-snowflake
cp profiles.yml.example ~/.dbt/profiles.yml   # fill in account + key path
dbt debug                  # test the connection
dbt run                    # build staging + marts
dbt test                   # run data tests
dbt snapshot               # capture customer history
dbt source freshness       # check Fivetran sync freshness
dbt docs generate && dbt docs serve   # lineage graph
```

## 3. Run from Fivetran
1. Push this folder to a GitHub repo.
2. In Fivetran: Transformations -> dbt Core -> connect the repo
   (add Fivetran's deploy key to the repo when prompted).
3. Create a job, e.g. `dbt run`, `dbt test`, `dbt snapshot`.
4. Schedule it to run after the Google Sheets connector syncs.

Fivetran uses the Snowflake destination credentials, so `profiles.yml` is
not needed there. FIVETRAN_ROLE already has CREATE SCHEMA on
FIVETRAN_DEMO, so it can create STAGING, MARTS and SNAPSHOTS.

## Demo talking points
- **Soft deletes**: staging filters `_fivetran_deleted = true`.
- **Freshness**: `loaded_at_field: _fivetran_synced` on sources.
- **Incremental changes**: update a row in the sheet, sync, `dbt run` and
  see the marts change.
- **SCD Type 2**: change a customer's city (and its updated_at), sync,
  `dbt snapshot`, then:
  ```sql
  select customer_id, city, dbt_valid_from, dbt_valid_to
  from FIVETRAN_DEMO.SNAPSHOTS.CUSTOMERS_SNAPSHOT
  order by customer_id, dbt_valid_from;
  ```
- **Tests**: unique, not_null, accepted_values, relationships.
