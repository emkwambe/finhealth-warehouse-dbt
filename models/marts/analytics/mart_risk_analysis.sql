-- Risk analysis mart

{{ config(materialized='table') }}

with customers as (
    select * from {{ ref('dim_customer') }}
)

select
    customer_id,
    generation,
    state,
    income_tier,
    annual_income,
    financial_health_score,
    
    -- Risk Tier
    case
        when financial_health_score >= 80 then 1
        when financial_health_score >= 60 then 2
        when financial_health_score >= 40 then 3
        when financial_health_score >= 20 then 4
        else 5
    end as risk_tier,
    
    case
        when financial_health_score >= 80 then 'Low Risk'
        when financial_health_score >= 60 then 'Moderate Risk'
        when financial_health_score >= 40 then 'Elevated Risk'
        when financial_health_score >= 20 then 'High Risk'
        else 'Critical Risk'
    end as risk_category,
    
    -- Risk Flags
    case when credit_utilization > 0.75 then 1 else 0 end as high_utilization_flag,
    case when payment_on_time_rate < 80 then 1 else 0 end as payment_risk_flag,
    case when literacy_score < 50 then 1 else 0 end as low_literacy_flag,
    
    payment_on_time_rate,
    credit_utilization,
    literacy_score

from customers
