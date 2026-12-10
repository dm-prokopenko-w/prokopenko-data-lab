{{ config(
    materialized='incremental',
    unique_key='payment_id',
    incremental_strategy='merge'
) }}
SELECT 
    p.payment_id AS payment_id, 
    p.sale_id, 
    p.payment_date,
    c.car_key,
    s.showroom_key,
    p.customer_id,
    p.payment_kind,
    p.amount,
    p.loaded_at 
FROM {{ ref('stg_payments') }}  p
JOIN {{ ref('dim_car') }} c ON c.brand = p.brand 
    AND c.model = p.model
JOIN {{ ref('dim_showroom') }}  s ON s.showroom = p.showroom
{% if is_incremental() %}
WHERE p.loaded_at > (SELECT MAX(loaded_at) FROM {{ this }})
{% endif %}