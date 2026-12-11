{% test unique_combination(model, combination_of_columns) %}
{#
  Fails for every combination of the listed columns that appears more than once.
  Written here instead of importing a package so the project has no dependencies.
#}
select
    {{ combination_of_columns | join(', ') }},
    count(*) as row_count
from {{ model }}
group by {{ combination_of_columns | join(', ') }}
having count(*) > 1
{% endtest %}
