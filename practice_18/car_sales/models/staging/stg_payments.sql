-- models/staging/stg_payments.sql
select
    cast(payment_id as integer) as payment_id,
    cast(sale_id as integer) as sale_id,
    cast(customer_id as integer) as customer_id,
    cast(amount  as integer) as amount,
    cast(payment_date  as date) as payment_date,
    payment_kind, 
    showroom, 
    brand, 
    model, 
    loaded_at 
from {{ source('raw', 'payments') }}