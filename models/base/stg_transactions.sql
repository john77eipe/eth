select
hash,
block_number,
date,
from_address,
to_address,
value,
receipt_contract_address,
input


from {{ source('eth_models', 'transactions')}}
where date>='2026-11-01' and date<='2026-11-02'