with source as (
    select * from {{ source('raw', 'raw_products') }}
)

select
    product_id,
    product_name,
    product_type,
    monthly_fee,
    credit_limit
from source
