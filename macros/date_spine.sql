{#
  One row per calendar day between two dates, written once per warehouse.
  Used by dim_date so the calendar comes from project variables, not from the data.
#}
{% macro date_spine(start_date, end_date) -%}
    {#- day count is worked out in Jinja so Snowflake's GENERATOR gets a constant rowcount -#}
    {%- set d0 = modules.datetime.datetime.strptime(start_date, '%Y-%m-%d') -%}
    {%- set d1 = modules.datetime.datetime.strptime(end_date, '%Y-%m-%d') -%}
    {%- set n_days = (d1 - d0).days + 1 -%}
    {%- if target.type == 'snowflake' -%}
        {#- seq4() can skip numbers, so row_number() gives the gap free day offset -#}
        select dateadd(day, row_number() over (order by seq4()) - 1, to_date('{{ start_date }}')) as calendar_date
        from table(generator(rowcount => {{ n_days }}))
    {%- else -%}
        select cast(d as date) as calendar_date
        from generate_series(date '{{ start_date }}', date '{{ end_date }}', interval 1 day) as t(d)
    {%- endif -%}
{%- endmacro %}

{# ISO day of week (Monday = 1 ... Sunday = 7), spelled differently per warehouse #}
{% macro iso_dow(column_name) -%}
    {%- if target.type == 'snowflake' -%}
        dayofweekiso({{ column_name }})
    {%- else -%}
        isodow({{ column_name }})
    {%- endif -%}
{%- endmacro %}

{# Capitalise a single word ("DRINK" / "drink" -> "Drink"). initcap() does not exist in every warehouse. #}
{% macro title_case(column_name) -%}
    upper(left(trim({{ column_name }}), 1)) || lower(substr(trim({{ column_name }}), 2))
{%- endmacro %}
