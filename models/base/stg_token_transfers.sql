select
transaction_hash,
date,
token_address,
value

from {{ source('eth_models','token_transfers')}}
where date>='2026-11-01' and date<='2026-11-02'