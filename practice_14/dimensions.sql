-- Завдання 1

SELECT
  (SELECT COUNT(*) FROM car_sales_raw.sales) AS sales_rows,
  (SELECT COUNT(*) FROM car_sales_raw.payments) AS payments_rows;

  -- Завдання 2

CREATE OR REPLACE TABLE car_sales_dwh.dim_date (
    date_key    int,         
    full_date   date NOT NULL,
    year        int NOT NULL,
    quarter     int NOT NULL,
    month       int NOT NULL,
    day_of_week int NOT NULL,            
    is_weekend  boolean NOT NULL
) AS 
SELECT CAST(FORMAT_DATE('%Y%m%d', full_date) AS INT64) AS date_key,
    full_date AS full_date,
    EXTRACT(YEAR FROM full_date) AS year,
    EXTRACT(QUARTER FROM full_date) AS quarter,
    EXTRACT(MONTH FROM full_date) AS month,
    CAST(FORMAT_DATE('%u', full_date) AS INT64) AS day_of_week,
    CAST(FORMAT_DATE('%u', full_date) AS INT64) IN (6, 7) AS is_weekend
FROM UNNEST(GENERATE_DATE_ARRAY(DATE '2026-01-01', DATE '2026-06-30')) AS full_date;

-- Завдання 3.1

CREATE OR REPLACE TABLE car_sales_dwh.dim_car (
    car_key     int,         
    brand       string NOT NULL,
    model       string NOT NULL
) AS 
WITH all_cars AS (
  SELECT 
      s.brand AS brand,
      s.model AS model 
  FROM car_sales_raw.sales AS s
  UNION DISTINCT
  SELECT 
      p.brand AS brand,
      p.model AS model 
  FROM car_sales_raw.payments p
)
SELECT ROW_NUMBER() OVER (ORDER BY brand, model) AS car_key,
      brand AS brand,
      model AS model 
FROM all_cars;

CREATE OR REPLACE TABLE car_sales_dwh.dim_showroom (
    showroom_key  int,         
    showroom      string NOT NULL
) AS 
WITH all_showroom AS (
  SELECT 
      s.showroom
  FROM car_sales_raw.sales AS s
  UNION DISTINCT
  SELECT 
      p.showroom  
  FROM car_sales_raw.payments p
)
SELECT ROW_NUMBER() OVER (ORDER BY showroom) AS showroom_key ,
  showroom  
FROM all_showroom;

-- Завдання 3.2

CREATE OR REPLACE TABLE car_sales_dwh.dim_customer(
    customer_key        INT64,         
    customer_id         INT64,         
    customer_name       STRING,
    customer_city       STRING
) AS 
WITH all_customers AS (
    SELECT 
        s.customer_id     AS customer_id,
        s.customer_name   AS customer_name, 
        s.customer_city   AS customer_city,
        s.sale_date       AS record_date
    FROM car_sales_raw.sales AS s
    UNION ALL
    SELECT 
        p.customer_id     AS customer_id,
        p.customer_name   AS customer_name,
        p.customer_city   AS customer_city,
        p.payment_date    AS record_date
    FROM car_sales_raw.payments p
),selected_customers AS(
    SELECT 
        customer_id     AS customer_id,
        customer_name   AS customer_name, 
        customer_city   AS customer_city,
        record_date       AS record_date
    FROM all_customers
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY record_date DESC
    ) = 1
)
SELECT  
    ROW_NUMBER() OVER (ORDER BY customer_id) AS customer_key,
    customer_id AS customer_id,
    customer_name  AS customer_name,
    customer_city AS customer_city
FROM selected_customers;

-- Завдання 4

CREATE OR REPLACE TABLE car_sales_dwh.dim_manager(
    manager_key     INT64,         
    manager_id      INT64,         
    manager_name    STRING,
    showroom        STRING,
    valid_from      DATE,
    valid_to        DATE,
    is_current      BOOL
) AS 
WITH sales_valid_from AS (
  SELECT  
    manager_id,
    manager_name,
    showroom,
    MIN(sale_date) AS valid_from
  FROM car_sales_raw.sales 
  GROUP BY manager_id, manager_name, showroom
), all_sales AS (
    SELECT  
      manager_id,
      manager_name,
      showroom,
      valid_from,
      COALESCE(
        DATE_SUB(
          LEAD(valid_from) OVER (PARTITION BY manager_id ORDER BY valid_from),
          INTERVAL 1 DAY
        ),
        DATE '9999-12-31'
      ) AS valid_to
    FROM sales_valid_from
)
SELECT  
    ROW_NUMBER() OVER (ORDER BY manager_id, valid_from) AS manager_key,
    manager_id,
    manager_name,
    showroom,
    valid_from,
    valid_to,
    CASE
      WHEN valid_to = DATE '9999-12-31' THEN TRUE
    ELSE FALSE
      END AS is_current 
FROM all_sales;

-- Завдання 5

CREATE OR REPLACE TABLE car_sales_dwh.dim_sale_terms(
    sale_terms_key   INT64,         
    payment_type  STRING,         
    trade_in      BOOL
) AS 
WITH all_sales AS (
  SELECT 
    payment_type,
    trade_in
  FROM car_sales_raw.sales
  GROUP BY payment_type, trade_in
)
SELECT  
    ROW_NUMBER() OVER (ORDER BY payment_type, trade_in) AS sale_terms_key,
    payment_type,
    trade_in
FROM all_sales;