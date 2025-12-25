-- Dimension table for customers

{{ config(materialized='table') }}

with metrics as (
    select * from {{ ref('int_customer_metrics') }}
)

select
    customer_id,
    age,
    case
        when age < 25 then 'Gen Z'
        when age < 40 then 'Millennial'
        when age < 55 then 'Gen X'
        when age < 70 then 'Boomer'
        else 'Silent'
    end as generation,
    state,
    income_tier,
    annual_income,
    monthly_income,
    education_level,
    total_liquid,
    credit_utilization,
    utilization_rating,
    payment_on_time_rate,
    literacy_score,
    
    -- Financial Health Score (0-100)
    round(
        (payment_on_time_rate * 0.30) +
        ((1 - credit_utilization) * 100 * 0.25) +
        (literacy_score * 0.20) +
        (case when total_liquid > monthly_income * 3 then 100 else (total_liquid / (monthly_income * 3)) * 100 end * 0.25),
        1
    ) as financial_health_score,
    
    current_timestamp as dbt_updated_at

from metrics
