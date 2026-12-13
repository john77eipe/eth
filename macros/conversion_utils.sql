{% macro ethereum_conversion(column_name) %}

sum( {{ column_name }})/1e18

{% endmacro %}


{% macro stablecoin_conversion(column_name) %}

sum( {{ column_name }})/1e6

{% endmacro %}


{% macro conversion(column_name, decimals) %}

sum( {{ column_name }})/1e{{ decimals }}

{% endmacro %}


{% macro valid_stablecoin_addresses() %}

{% set query %}
select
contract_address
from {{ref('stablecoins')}}
{% endset %}

{% if execute %}
    {% set results =  run_query(query) %}
    {% set result_list = results.columns[0].values() %}
{% else %}
    {% set result_list = [] %}
{% endif %}

{% set result_addr = [] %}

{% for i in result_list %}
    {% do result_addr.append("'"~i~"'") %}
{% endfor %}

{% for address in result_addr %}
    {% do log('contract_address: ' ~ address, info = True) %}
{% endfor %}

{{ return(result_addr | join(', '))}}

{% endmacro %}