WITH t AS (
SELECT
    s.showroom, 
    sh.region 
FROM {{ ref('stg_sales') }} AS s
LEFT JOIN {{ ref('showrooms') }} AS sh
    ON s.showroom = sh.showroom
GROUP BY s.showroom, sh.region 
UNION
SELECT
    p.showroom, 
    sh.region 
FROM {{ ref('stg_payments') }} AS p
LEFT JOIN {{ ref('showrooms') }} AS sh
    ON p.showroom = sh.showroom
GROUP BY p.showroom, sh.region 
)
SELECT
    ROW_NUMBER() OVER(ORDER BY showroom, region) AS showroom_key,
    showroom, 
    region 
FROM t
ORDER BY showroom, region 