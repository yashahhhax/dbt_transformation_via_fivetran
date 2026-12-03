{% macro log_run_results(results) %}
  {% if execute and results | length > 0 %}
    {% set values = [] %}
    {% for r in results %}
      {% set rows = none %}
      {% if r.adapter_response %}
        {% set rows = r.adapter_response.get('rows_affected') %}
      {% endif %}
      {% set msg = (r.message or '') | string | replace("'", "''") %}
      {% do values.append(
        "('" ~ invocation_id ~ "', '" ~ run_started_at ~ "', '" ~ target.name ~ "', '"
        ~ r.node.name ~ "', '" ~ r.node.resource_type ~ "', '" ~ r.status ~ "', "
        ~ (r.execution_time or 0) ~ ", " ~ (rows if rows is not none else 'null') ~ ", '"
        ~ msg[:1000] ~ "', current_timestamp())"
      ) %}
    {% endfor %}

    insert into {{ target.database }}.DBT_AUDIT.MODEL_RUN_LOG
    values {{ values | join(',\n') }};

    call {{ target.database }}.DBT_AUDIT.SEND_RUN_REPORT('{{ invocation_id }}');
  {% endif %}
{% endmacro %}