-- Завдання 1

SELECT MAX(days_to_delivery) AS max_days_to_delivery
FROM analytics.fct_sales;

-- Максимальний строк доставки автомобіля становить 16 днів.

-- Завдання 2

-- Запуск із report_start_date = 2026-01-01: 30 рядків.

-- Запуск із report_start_date = 2026-04-01: 15 рядків.

-- Завдання 3

SELECT COUNT(*)
FROM analytics.dim_date;

-- 365 рядків.

-- Завдання 4.2

INSERT INTO raw.payments (payment_id, sale_id, payment_date, amount, payment_kind, customer_id, customer_name, customer_city, showroom, brand, model, loaded_at)
VALUES ('259', '10116', '2026-06-30', '430000', 'balance', '2112', 'Богдан Клименко', 'Львів', 'Львів', 'Hyundai', 'Elantra', '2026-07-01 02:00:00+00');

-- Звичайний dbt run для fct_payments: [MERGE 1].
-- dbt run --full-refresh для fct_payments: [SELECT 259].

-- Завдання 5.2

UPDATE raw.sales
SET delivery_date = '2026-07-02'
WHERE sale_id = '10116';

SELECT 
    sale_id,
    delivery_date,
    dbt_valid_from,
    dbt_valid_to 
FROM analytics_snapshots.sales_snapshot
WHERE sale_id = '10116'
ORDER BY dbt_valid_from ASC;

-- Кількість версій угоди 10116 у snapshot: 2.
-- Порожня delivery_date у версії із заповненим dbt_valid_to.
