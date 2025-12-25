with source as (
    select * from {{ source('raw', 'raw_transactions') }}
)

select
    transaction_id,
    customer_id,
    cast(transaction_date as date) as transaction_date,
    transaction_type,
    amount,
    abs(amount) as amount_abs,
    case when amount < 0 then 'Debit' else 'Credit' end as flow_direction,
    category,
    is_recurring
from source
