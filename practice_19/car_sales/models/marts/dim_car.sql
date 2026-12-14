-- models/marts/dim_car.sql
WITH t AS (
SELECT
    brand, 
    model
FROM {{ ref('stg_sales') }}
GROUP BY brand, model
UNION
SELECT
    brand, 
    model
FROM {{ ref('stg_payments') }}
GROUP BY brand, model
)
SELECT
    ROW_NUMBER() OVER(ORDER BY brand, model) AS car_key,
    brand, 
    model
FROM t
ORDER BY brand, model