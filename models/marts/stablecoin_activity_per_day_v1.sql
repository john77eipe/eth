{{ config(tags=['stablecoin'], grants = {'select': ['TESTER']})}}

select
t.date,
t.token_address,
s.type,
s.symbol,
{{ stablecoin_conversion('t.value') }} as total_usd_value

from {{ ref('stg_token_transfers') }} t
left join {{ ref('stablecoins')}} s
on t.token_address = s.contract_address
where s.contract_address is not null

{# where lower(t.token_address) in ( {{ valid_stablecoin_addresses() }} ) #}

group by 
t.date,
t.token_address,
s.type,
s.symbol
