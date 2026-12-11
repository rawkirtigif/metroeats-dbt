{#
  Use the custom schema exactly as written in dbt_project.yml (staging,
  intermediate, marts, snapshots) instead of dbt's default <target>_<custom>.
  That keeps the layers visible as separate schemas in Snowflake.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
