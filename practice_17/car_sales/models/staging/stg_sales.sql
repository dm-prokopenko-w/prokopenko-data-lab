SELECT
    cast(sale_id AS integer) AS sale_id,
    cast(customer_id AS integer) AS customer_id,
    cast(sale_price AS integer) AS sale_price,
    cast(discount AS integer) AS discount,
    cast(sale_date AS date) AS sale_date,
    cast(delivery_date AS date) AS delivery_date,
    brand, 
    model, 
    showroom, 
    payment_type
FROM {{ source('raw', 'sales') }}