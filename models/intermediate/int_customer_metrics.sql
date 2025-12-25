-- Aggregates key metrics per customer

with customers as (
    select * from {{ ref('stg_customers') }}
),

latest_balances as (
    select
        customer_id,
        total_liquid,
        credit_utilization,
        utilization_rating
    from {{ ref('stg_account_balances') }}
    qualify row_number() over (partition by customer_id order by snapshot_date desc) = 1
),

payment_metrics as (
    select
        customer_id,
        count(*) as total_payments,
        sum(case when is_on_time then 1 else 0 end) as on_time_payments,
        round(sum(case when is_on_time then 1 else 0 end) * 100.0 / count(*), 1) as on_time_rate,
        avg(days_late) as avg_days_late
    from {{ ref('stg_payment_history') }}
    group by customer_id
),

literacy as (
    select
        customer_id,
        literacy_score
    from {{ ref('stg_financial_surveys') }}
)

select
    c.customer_id,
    c.age,
    c.state,
    c.income_tier,
    c.annual_income,
    c.monthly_income,
    c.education_level,
    
    -- Balance metrics
    coalesce(b.total_liquid, 0) as total_liquid,
    coalesce(b.credit_utilization, 0) as credit_utilization,
    b.utilization_rating,
    
    -- Payment metrics
    coalesce(p.on_time_rate, 100) as payment_on_time_rate,
    coalesce(p.avg_days_late, 0) as avg_days_late,
    
    -- Literacy
    coalesce(l.literacy_score, 50) as literacy_score

from customers c
left join latest_balances b on c.customer_id = b.customer_id
left join payment_metrics p on c.customer_id = p.customer_id
left join literacy l on c.customer_id = l.customer_id
