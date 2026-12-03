-- Завдання 1

SELECT 
  country, 
  COUNT(id) AS users_count 
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY  country
ORDER BY users_count DESC
LIMIT 10;

-- Завдання 2

SELECT 
  p.category,
  COUNT(oi.order_id) AS items_sold, 
  ROUND(SUM(sale_price),2) AS revenue 
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.products` p ON oi.product_id = p.id
GROUP BY p.category
ORDER BY revenue DESC;

-- Завдання 3

SELECT 
  status,
  COUNT(order_id) AS orders_count
FROM `bigquery-public-data.thelook_ecommerce.orders` 
WHERE status = "Complete" OR status = "Shipped"
GROUP BY status;

-- Завдання 4

SELECT 
  FORMAT_DATE('%Y-%m', DATE(created_at)) AS month,
  COUNT(order_id) AS items_sold,
  ROUND(AVG(sale_price), 2) AS avg_price 
FROM `bigquery-public-data.thelook_ecommerce.order_items` 
WHERE EXTRACT(YEAR FROM created_at) >= 2024 AND EXTRACT(YEAR FROM created_at) < 2026
GROUP BY month
ORDER BY month;

-- Завдання 5

SELECT 
  p.category,
  ROUND(SUM(sale_price),2) AS revenue 
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.products` p ON oi.product_id = p.id
GROUP BY p.category
HAVING SUM(sale_price) > 100000
ORDER BY revenue DESC;

-- Завдання 6

SELECT 
  p.name AS product_name,
  p.brand,
  COUNT(oi.order_id) AS times_sold,
  SUM(oi.sale_price) AS revenue 
FROM `bigquery-public-data.thelook_ecommerce.products` p 
JOIN `bigquery-public-data.thelook_ecommerce.order_items` oi ON oi.product_id = p.id
GROUP BY p.name, p.brand
ORDER BY revenue DESC
LIMIT 10;

-- Завдання 7

SELECT 
  p.category,
  COUNT(p.id) AS total_items,
  COUNTIF(oi.returned_at IS NOT NULL) AS returned_items,
  ROUND((((COUNTIF(oi.returned_at IS NOT NULL) / COUNT(p.id)) * 100)),1) AS return_rate_pct  
FROM `bigquery-public-data.thelook_ecommerce.products` p 
JOIN `bigquery-public-data.thelook_ecommerce.order_items` oi ON oi.product_id = p.id
GROUP BY p.category
ORDER BY return_rate_pct DESC;

-- Завдання 8

WITH t AS(
  SELECT DISTINCT
    p.category,
    u.age,
    u.id AS user_id
  FROM `bigquery-public-data.thelook_ecommerce.products` p 
  JOIN `bigquery-public-data.thelook_ecommerce.order_items` oi ON oi.product_id = p.id
  JOIN `bigquery-public-data.thelook_ecommerce.users` u ON oi.user_id = u.id
)
SELECT 
  t.category AS category,
  COUNT(t.user_id) AS buyers,
  AVG(t.age) AS avg_age 
FROM t
GROUP BY t.category
ORDER BY avg_age DESC;


-- Завдання 9

SELECT 
  FORMAT_DATE('%Y-%m', DATE(created_at)) AS month,
  SUM(sale_price) AS revenue,
  RANK() OVER (ORDER BY SUM(sale_price) DESC) AS revenue_rank 
FROM `bigquery-public-data.thelook_ecommerce.order_items` 
WHERE EXTRACT(YEAR FROM created_at) = 2025
GROUP BY month
ORDER BY revenue_rank;

-- Завдання 10

WITH t AS (SELECT 
  FORMAT_DATE('%Y-%m', DATE(created_at)) AS month,
  SUM(sale_price) AS revenue
FROM `bigquery-public-data.thelook_ecommerce.order_items` 
WHERE EXTRACT(YEAR FROM created_at) = 2025
GROUP BY month)
SELECT 
  month, 
  revenue, 
  LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue, 
  ROUND((
    ((revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month))*100
  ),1) AS growth_pct
FROM t
ORDER BY month;

-- Завдання 11

SELECT 
  p.category,
  p.name AS product_name,
  SUM(oi.sale_price) AS revenue,
  ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(oi.sale_price) DESC) AS rank_in_category 
FROM `bigquery-public-data.thelook_ecommerce.products`  p
JOIN `bigquery-public-data.thelook_ecommerce.order_items` oi ON oi.product_id = p.id
GROUP BY p.category, p.name
QUALIFY rank_in_category <= 3
ORDER BY p.category, rank_in_category;