with source as (
    select * from {{ source('raw', 'raw_customers') }}
)

select
    customer_id,
    age,
    state,
    income_bracket,
    annual_income,
    annual_income / 12 as monthly_income,
    education_level,
    employment_status,
    case
        when annual_income < 35000 then 'Low'
        when annual_income < 75000 then 'Medium'
        when annual_income < 125000 then 'High'
        else 'Very High'
    end as income_tier,
    created_at,
    updated_at
from source
