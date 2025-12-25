with source as (
    select * from {{ source('raw', 'raw_account_balances') }}
)

select
    balance_id,
    customer_id,
    cast(snapshot_date as date) as snapshot_date,
    checking_balance,
    savings_balance,
    checking_balance + savings_balance as total_liquid,
    credit_balance,
    credit_limit,
    credit_utilization,
    case
        when credit_utilization < 0.1 then 'Excellent'
        when credit_utilization < 0.3 then 'Good'
        when credit_utilization < 0.5 then 'Fair'
        when credit_utilization < 0.75 then 'Poor'
        else 'Critical'
    end as utilization_rating
from source
