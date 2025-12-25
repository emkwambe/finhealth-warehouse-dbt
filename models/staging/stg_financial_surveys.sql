with source as (
    select * from {{ source('raw', 'raw_financial_surveys') }}
)

select
    survey_id,
    customer_id,
    cast(survey_date as date) as survey_date,
    M4_correct,
    M6_correct,
    M7_correct,
    M8_correct,
    M9_correct,
    M10_correct,
    M31_correct,
    (M4_correct + M6_correct + M7_correct + M8_correct + M9_correct + M10_correct + M31_correct) as total_correct,
    round((M4_correct + M6_correct + M7_correct + M8_correct + M9_correct + M10_correct + M31_correct) / 7.0 * 100, 1) as literacy_score
from source
