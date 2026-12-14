SELECT
    s.sale_id,
    s.sale_date,
    s.delivery_date,
    {{ days_between("s.sale_date", "s.delivery_date") }} AS days_to_delivery,
    dc.car_key,
    sh.showroom_key ,
    s.customer_id,
    s.payment_type, 
    s.sale_price, 
    s.discount 
FROM {{ ref('stg_sales') }} AS s
LEFT JOIN {{ ref('dim_car') }} AS dc ON s.brand = dc.brand AND s.model = dc.model
LEFT JOIN {{ ref('dim_showroom') }} AS sh ON s.showroom = sh.showroom

