-- macros/classify_risk_tier.sql
-- ================================================================================
-- Macro: Classify Risk Tier
-- Assigns risk tier based on financial health score
-- ================================================================================

{% macro classify_risk_tier(health_score, return_type='tier_id') %}

{% if return_type == 'tier_id' %}
    case
        when {{ health_score }} >= {{ var('tier_1_min', 80) }} then 1
        when {{ health_score }} >= {{ var('tier_2_min', 60) }} then 2
        when {{ health_score }} >= {{ var('tier_3_min', 40) }} then 3
        when {{ health_score }} >= {{ var('tier_4_min', 20) }} then 4
        else 5
    end
{% elif return_type == 'tier_name' %}
    case
        when {{ health_score }} >= {{ var('tier_1_min', 80) }} then 'Low Risk'
        when {{ health_score }} >= {{ var('tier_2_min', 60) }} then 'Standard'
        when {{ health_score }} >= {{ var('tier_3_min', 40) }} then 'Elevated'
        when {{ health_score }} >= {{ var('tier_4_min', 20) }} then 'High Risk'
        else 'Critical'
    end
{% elif return_type == 'color' %}
    case
        when {{ health_score }} >= {{ var('tier_1_min', 80) }} then 'green'
        when {{ health_score }} >= {{ var('tier_2_min', 60) }} then 'blue'
        when {{ health_score }} >= {{ var('tier_3_min', 40) }} then 'yellow'
        when {{ health_score }} >= {{ var('tier_4_min', 20) }} then 'orange'
        else 'red'
    end
{% endif %}

{% endmacro %}


-- ================================================================================
-- Macro: Safe Divide
-- Prevents division by zero errors
-- ================================================================================

{% macro safe_divide(numerator, denominator, precision=2) %}
    case
        when {{ denominator }} = 0 or {{ denominator }} is null then null
        else round(({{ numerator }}::numeric / {{ denominator }}::numeric), {{ precision }})
    end
{% endmacro %}


-- ================================================================================
-- Macro: Generate Surrogate Key
-- Creates consistent surrogate keys from multiple columns
-- ================================================================================

{% macro generate_surrogate_key(columns) %}
    {{ dbt_utils.generate_surrogate_key(columns) }}
{% endmacro %}
