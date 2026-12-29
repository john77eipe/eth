

{# 
    This macro finds PR schemas (pr_<number>, pr_<number>_marts...) that haven't changed for a number of days and drops them 
    The macro defaults to 7 days, but can be configured with the input argument age_in_days
    A schema counts as changed when the schema itself or any table or view in it was altered
    Sample usage with different date:
        dbt run-operation pr_schema_cleanup --args "{'database_to_clean': 'analytics','age_in_days':'15'}"
#}
{% macro pr_schema_cleanup(database_to_clean, age_in_days=7) %}

    {% set find_old_schemas %}
        select 
            'drop schema {{ database_to_clean }}.'||s.schema_name||';'
        from {{ database_to_clean }}.information_schema.schemata as s
        left join {{ database_to_clean }}.information_schema.tables as t
            on t.table_schema = s.schema_name
        where
            s.catalog_name = '{{ database_to_clean | upper }}'
            and regexp_like(s.schema_name, 'pr_[0-9]+(_.*)?', 'i')
        group by s.schema_name, s.last_altered
        having greatest(s.last_altered, coalesce(max(t.last_altered), s.last_altered))
            <= (current_date() - interval '{{ age_in_days }} days')
    {% endset %}

    {% if execute %}

        {{ log('Schema drop statements:' ,True) }}

        {% set schema_drop_list = run_query(find_old_schemas).columns[0].values() %}

        {% for schema_to_drop in schema_drop_list %}
            {% do run_query(schema_to_drop) %}
            {{ log(schema_to_drop ,True) }}
        {% endfor %}

    {% endif %}

{% endmacro %}