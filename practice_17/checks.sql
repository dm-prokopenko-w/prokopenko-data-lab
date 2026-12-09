-- Завдання 2.2
-- stg_sales створено як view.

-- Завдання 3.2
-- dim_car містить 11 рядків.

-- Завдання 4

SELECT 
    brand, 
    SUM(revenue) AS total_revenue 
FROM analytics.brand_monthly_revenue
GROUP BY brand
ORDER BY total_revenue DESC;

-- Найбільша виручка у Skoda — 32 040 000 грн.

-- Завдання 5
-- stg_payments безпосередньо використовують dim_car і dim_showroom.
-- fct_sales залежить від stg_payments опосередковано через dim_car і dim_showroom: так.
