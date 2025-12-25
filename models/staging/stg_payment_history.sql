with source as (
    select * from {{ source('raw', 'raw_payment_history') }}
)

select
    payment_id,
    customer_id,
    cast(due_date as date) as due_date,
    cast(payment_date as date) as payment_date,
    payment_type,
    amount_due,
    amount_paid,
    is_on_time,
    days_late,
    case
        when days_late = 0 then 'On Time'
        when days_late <= 7 then 'Slightly Late'
        when days_late <= 30 then 'Late'
        else 'Very Late'
    end as payment_status
from source
