select
    sum(value) as total_amount
from {{ ref('transactions_enriched') }}

having total_amount < 0