-- Завдання 1.1

CREATE OR REPLACE TABLE car_sales_dwh.fact_sales(
    sale_id             INT64,         
    sale_date_key       INT64,         
    delivery_date_key   INT64,         
    car_key             INT64,         
    customer_key        INT64,         
    showroom_key        INT64,         
    manager_key         INT64,         
    sale_terms_key      INT64,         
    sale_price          INT64,         
    discount            INT64
) AS 
SELECT  
    r.sale_id,
    dd.date_key AS sale_date_key,
    CAST(FORMAT_DATE('%Y%m%d', r.delivery_date) AS INT64) AS delivery_date_key,
    dc.car_key,
    dcus.customer_key,
    ds.showroom_key,
    dm.manager_key,
    dst.sale_terms_key,
    r.sale_price,
    r.discount
FROM car_sales_raw.sales r
LEFT JOIN car_sales_dwh.dim_date dd ON CAST(FORMAT_DATE('%Y%m%d', r.sale_date) AS INT64) = dd.date_key
LEFT JOIN car_sales_dwh.dim_car dc ON r.brand = dc.brand 
  AND r.model = dc.model
LEFT JOIN car_sales_dwh.dim_customer dcus ON dcus.customer_id = r.customer_id 
  AND dcus.customer_name = r.customer_name 
  AND dcus.customer_city = r.customer_city
LEFT JOIN car_sales_dwh.dim_showroom ds ON ds.showroom = r.showroom
LEFT JOIN car_sales_dwh.dim_manager dm ON dm.manager_id = r.manager_id
  AND dm.manager_name = r.manager_name
  AND r.sale_date BETWEEN dm.valid_from AND dm.valid_to
LEFT JOIN car_sales_dwh.dim_sale_terms dst ON dst.payment_type = r.payment_type
  AND dst.trade_in = r.trade_in;

-- Завдання 1.2

  SELECT
  (SELECT COUNT(*) FROM car_sales_dwh.fact_sales) AS fact_rows,
  (SELECT COUNT(*) FROM car_sales_raw.sales) AS sales_rows;

-- fact_rows = 120, sales_rows = 120; числа збігаються: так.

-- Завдання 2.1

 SELECT 
  dc.brand,
  dd.month,
  COUNT(dc.car_key) AS cars_sold,
  SUM(fs.sale_price) AS revenue
FROM car_sales_dwh.fact_sales fs
LEFT JOIN car_sales_dwh.dim_car dc ON fs.car_key = dc.car_key
LEFT JOIN car_sales_dwh.dim_date dd ON dd.date_key = fs.sale_date_key
GROUP BY dc.brand, dd.month
ORDER BY dc.brand, dd.month;

-- Завдання 2.2.1

SELECT 
  dm.showroom,
  SUM(fs.sale_price) AS revenue
FROM car_sales_dwh.fact_sales fs
LEFT JOIN car_sales_dwh.dim_manager dm ON fs.manager_key = dm.manager_key
WHERE dm.manager_name = 'Олена Коваль'
GROUP BY dm.showroom
ORDER BY dm.showroom;

-- Завдання 2.2.2

SELECT 
  dm2.showroom,
  SUM(fs.sale_price) AS revenue
FROM car_sales_dwh.fact_sales fs
LEFT JOIN car_sales_dwh.dim_manager dm ON fs.manager_key = dm.manager_key
LEFT JOIN car_sales_dwh.dim_manager dm2 ON dm.manager_id = dm2.manager_id
WHERE dm.manager_name = 'Олена Коваль'
  AND dm2.is_current = TRUE
GROUP BY dm2.showroom
ORDER BY dm2.showroom;

-- У першому запиті виручка Олени Коваль, віднесена до салону Київ: 10 995 000 грн.
-- У другому запиті рядка Київ немає: ні.

-- Завдання 3.1

CREATE OR REPLACE TABLE car_sales_dwh.fact_payments (
    payment_id             INT64,         
    sale_id              INT64,         
    payment_date_key   INT64,         
    customer_key        INT64,         
    showroom_key        INT64,         
    car_key         INT64,         
    payment_kind      STRING,         
    amount            INT64
) AS 
SELECT 
  p.payment_id,
  p.sale_id,
  CAST(FORMAT_DATE('%Y%m%d', p.payment_date) AS INT64) AS payment_date_key,
  dcus.customer_key,
  ds.showroom_key,
  dc.car_key,
  p.payment_kind,
  p.amount
FROM car_sales_raw.payments p
LEFT JOIN car_sales_dwh.dim_customer dcus ON dcus.customer_id = p.customer_id 
LEFT JOIN car_sales_dwh.dim_showroom ds ON ds.showroom = p.showroom
LEFT JOIN car_sales_dwh.dim_car dc ON p.brand = dc.brand 
  AND p.model = dc.model;

-- Завдання 3.2

SELECT
  (SELECT COUNT(*) 
  FROM car_sales_raw.payments p
  LEFT JOIN car_sales_dwh.dim_customer dcus ON dcus.customer_id = p.customer_id
  WHERE  dcus.customer_id IS NULL) AS payments_rows,
  (SELECT COUNT(*) 
  FROM car_sales_raw.payments p
  LEFT JOIN car_sales_raw.sales s ON p.customer_id = s.customer_id
  WHERE  s.customer_id IS NULL) AS sales_rows;

-- Якби dim_customer будували лише з car_sales_raw.sales, 10 платежів лишилися б без ключа покупця.

-- Завдання 4.1

CREATE OR REPLACE TABLE car_sales_dwh.fact_sale_lifecycle (
  sale_id                  INT64,
  first_payment_date_key   INT64,
  sale_date_key            INT64,
  paid_in_full_date_key    INT64,
  delivery_date_key        INT64,
  days_to_contract         INT64,
  days_to_full_payment     INT64,
  days_to_delivery         INT64
) AS
WITH payment_stats AS (
  SELECT
    sale_id,
    MIN(payment_date) AS first_payment_date,
    MAX(payment_date) AS last_payment_date,
    SUM(amount) AS total_paid
  FROM car_sales_raw.payments
  GROUP BY sale_id
),
deal_dates AS (
  SELECT
    ps.sale_id,
    ps.first_payment_date,
    s.sale_date,
    CASE
      WHEN s.sale_id IS NOT NULL AND ps.total_paid >= s.sale_price
        THEN ps.last_payment_date
    END AS paid_in_full_date,
    s.delivery_date
  FROM payment_stats AS ps
  LEFT JOIN car_sales_raw.sales AS s
    ON s.sale_id = ps.sale_id
),
date_keys AS (
  SELECT
    dd.sale_id,
    d_first.date_key AS first_payment_date_key,
    d_sale.date_key AS sale_date_key,
    d_paid.date_key AS paid_in_full_date_key,
    d_delivery.date_key AS delivery_date_key,
    dd.first_payment_date,
    dd.sale_date,
    dd.paid_in_full_date,
    dd.delivery_date
  FROM deal_dates AS dd
  LEFT JOIN car_sales_dwh.dim_date AS d_first
    ON d_first.full_date = dd.first_payment_date
  LEFT JOIN car_sales_dwh.dim_date AS d_sale
    ON d_sale.full_date = dd.sale_date
  LEFT JOIN car_sales_dwh.dim_date AS d_paid
    ON d_paid.full_date = dd.paid_in_full_date
  LEFT JOIN car_sales_dwh.dim_date AS d_delivery
    ON d_delivery.full_date = dd.delivery_date
)
SELECT
  sale_id,
  first_payment_date_key,
  sale_date_key,
  paid_in_full_date_key,
  delivery_date_key,
  DATE_DIFF(sale_date, first_payment_date, DAY) AS days_to_contract,
  DATE_DIFF(paid_in_full_date, sale_date, DAY) AS days_to_full_payment,
  DATE_DIFF(delivery_date, paid_in_full_date, DAY) AS days_to_delivery
FROM date_keys;

-- Завдання 4.2

SELECT
  COUNTIF(sale_date_key IS NULL) AS deposit_only_deals,
  COUNTIF(sale_date_key IS NOT NULL AND paid_in_full_date_key IS NULL) AS unpaid_contracts
FROM car_sales_dwh.fact_sale_lifecycle;

--deposit_only_deals - 10
--unpaid_contracts - 5

-- Завдання 5.1

CREATE OR REPLACE TABLE car_sales_dwh.fact_receivables_monthly (
  month_end_date_key    INT64,
  sale_id               INT64,
  showroom_key          INT64,
  debt_amount           INT64
) AS 
WITH month_ends AS (
  SELECT LAST_DAY(month_start) AS month_end
  FROM UNNEST(
    GENERATE_DATE_ARRAY(
      DATE '2026-01-01',
      DATE '2026-06-01',
      INTERVAL 1 MONTH
    )
  ) AS month_start
)
SELECT
  dd.date_key AS month_end_date_key,
  s.sale_id,
  ds.showroom_key,
  GREATEST(s.sale_price - SUM(COALESCE(p.amount, 0)), 0) AS debt_amount
FROM month_ends me
JOIN car_sales_raw.sales s
  ON s.sale_date <= me.month_end
LEFT JOIN car_sales_raw.payments p
  ON p.sale_id = s.sale_id
 AND p.payment_date <= me.month_end
LEFT JOIN car_sales_dwh.dim_showroom ds
  ON ds.showroom = s.showroom
JOIN car_sales_dwh.dim_date dd
  ON dd.full_date = me.month_end
GROUP BY dd.date_key, s.sale_id, ds.showroom_key, s.sale_price

-- Завдання 5.2

SELECT
  dm.full_date AS month_end,
  SUM(frm.debt_amount) AS total_debt
FROM car_sales_dwh.fact_receivables_monthly frm
JOIN car_sales_dwh.dim_date dm
  ON frm.month_end_date_key = dm.date_key
GROUP BY dm.full_date
ORDER BY month_end;

-- Борг клієнтів на кінець першого півріччя: 3 760 000 грн (значення за 30 червня).
