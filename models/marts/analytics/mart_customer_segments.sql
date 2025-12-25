-- Customer segmentation mart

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
    
    -- Behavioral Segment
    case
        when financial_health_score >= 80 and income_tier in ('High', 'Very High') then 'Affluent Secure'
        when financial_health_score >= 70 then 'Financially Healthy'
        when financial_health_score >= 50 and payment_on_time_rate >= 90 then 'Stable Payers'
        when financial_health_score >= 50 then 'Building Credit'
        when credit_utilization > 0.7 then 'Debt Stressed'
        else 'At Risk'
    end as customer_segment,
    
    -- Segment priority for targeting
    case
        when financial_health_score >= 80 and income_tier in ('High', 'Very High') then 1
        when financial_health_score >= 70 then 2
        when financial_health_score >= 50 and payment_on_time_rate >= 90 then 3
        when financial_health_score >= 50 then 4
        when credit_utilization > 0.7 then 5
        else 6
    end as segment_priority,
    
    total_liquid,
    credit_utilization,
    payment_on_time_rate,
    literacy_score

from customers
