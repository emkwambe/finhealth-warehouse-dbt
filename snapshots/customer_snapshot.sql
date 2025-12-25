-- snapshots/customer_snapshot.sql
-- ================================================================================
-- SNAPSHOT: Customer Historical Tracking (SCD Type 2)
-- 
-- Tracks changes to customer attributes over time, maintaining full history.
-- This enables:
-- - Point-in-time analysis ("what was the customer's status on date X?")
-- - Cohort analysis by attribute changes
-- - Risk tier migration analysis
--
-- Strategy: Timestamp-based (uses updated_at field)
-- ================================================================================

{% snapshot customer_snapshot %}

{{
    config(
        target_schema = 'snapshots',
        unique_key = 'customer_id',
        strategy = 'timestamp',
        updated_at = 'customer_updated_at',
        invalidate_hard_deletes = True
    )
}}

select
    customer_id,
    customer_status,
    age_years,
    age_band,
    income_bracket,
    income_band,
    state_code,
    credit_score_range,
    account_tenure_months,
    tenure_band,
    customer_created_at,
    customer_updated_at,
    
    -- Derived fields that might change
    total_products,
    active_products,
    overall_utilization_pct,
    preliminary_risk_tier,
    
    -- Hash of key attributes for change detection
    {{ dbt_utils.generate_surrogate_key([
        'customer_status',
        'income_bracket',
        'state_code',
        'credit_score_range',
        'preliminary_risk_tier'
    ]) }} as attribute_hash

from {{ ref('dim_customer') }}

{% endsnapshot %}
