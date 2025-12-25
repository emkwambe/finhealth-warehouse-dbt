-- macros/calculate_financial_health_score.sql
-- ================================================================================
-- Macro: Calculate Financial Health Score
-- Reusable scoring logic for financial health assessment
-- ================================================================================

{% macro calculate_financial_health_score(
    payment_velocity_score,
    credit_utilization_pct,
    savings_rate_pct,
    spending_to_income_pct,
    literacy_score
) %}

round((
    -- Payment velocity (30% weight)
    coalesce({{ payment_velocity_score }}, 50) * 0.30 +
    
    -- Credit utilization (25% weight) - lower is better
    (100 - least(coalesce({{ credit_utilization_pct }}, 30), 100)) * 0.25 +
    
    -- Savings rate (20% weight) - capped at 50% for scoring
    least(coalesce({{ savings_rate_pct }}, 0), 50) * 2 * 0.20 +
    
    -- Debt to income (15% weight)
    case 
        when {{ spending_to_income_pct }} is null then 50
        when {{ spending_to_income_pct }} <= 80 then 100
        when {{ spending_to_income_pct }} <= 100 then 70
        when {{ spending_to_income_pct }} <= 120 then 40
        else 10
    end * 0.15 +
    
    -- Financial literacy (10% weight)
    coalesce({{ literacy_score }}, 50) * 0.10
)::numeric, 1)

{% endmacro %}
