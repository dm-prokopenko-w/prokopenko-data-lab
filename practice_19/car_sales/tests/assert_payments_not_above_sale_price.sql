SELECT 
    s.sale_id,
    s.sale_price,
    SUM(p.amount) AS paid_amount 
FROM {{ ref('fct_sales') }} s
JOIN {{ ref('fct_payments') }} p ON s.sale_id = p.sale_id
GROUP BY s.sale_id, s.sale_price
HAVING SUM(p.amount) > s.sale_price