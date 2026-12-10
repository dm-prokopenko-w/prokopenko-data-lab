SELECT
    dc.brand,
    date_trunc('month', s.sale_date)::date AS sales_month,
    COUNT(*) AS cars_sold,
    SUM(s.sale_price) AS revenue 
FROM {{ ref('fct_sales') }} AS s
LEFT JOIN {{ ref('dim_car') }} AS dc ON s.car_key = dc.car_key
WHERE s.sale_date >= '{{ var("report_start_date") }}'
GROUP BY dc.brand, date_trunc('month', s.sale_date)::date
