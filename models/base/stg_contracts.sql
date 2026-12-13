select
address,
block_number,
block_timestamp,
bytecode,
date,
last_modified

from {{ source('eth_models', 'contracts')}}
where date>='2026-11-01' and date<='2026-11-02'