-- Сирі дані мережі автосалонів: схема raw, таблиці sales і payments.
-- Колонки з CSV зберігаються як текст — так, як їх вивантажила CRM;
-- типи приводять staging-моделі dbt.
-- Колонка loaded_at — службова: час, коли рядок потрапив у сховище.
--
-- Запуск (з папки, у якій лежить тека data):
--   docker cp data pg-car-sales:/data
--   docker exec pg-car-sales psql -U postgres -d car_sales -f /data/load_raw.sql
-- Повторний запуск створює таблиці заново.

CREATE SCHEMA IF NOT EXISTS raw;

DROP TABLE IF EXISTS raw.sales CASCADE;
CREATE TABLE raw.sales (
    sale_id       text,
    sale_date     text,
    delivery_date text,
    brand         text,
    model         text,
    customer_id   text,
    customer_name text,
    customer_city text,
    showroom      text,
    manager_id    text,
    manager_name  text,
    payment_type  text,
    trade_in      text,
    sale_price    text,
    discount      text
);

DROP TABLE IF EXISTS raw.payments CASCADE;
CREATE TABLE raw.payments (
    payment_id    text,
    sale_id       text,
    payment_date  text,
    amount        text,
    payment_kind  text,
    customer_id   text,
    customer_name text,
    customer_city text,
    showroom      text,
    brand         text,
    model         text,
    loaded_at     timestamptz NOT NULL DEFAULT now()
);

\copy raw.sales FROM '/data/sales.csv' WITH (FORMAT csv, HEADER true)
\copy raw.payments (payment_id, sale_id, payment_date, amount, payment_kind, customer_id, customer_name, customer_city, showroom, brand, model) FROM '/data/payments.csv' WITH (FORMAT csv, HEADER true)

-- Платежі потрапляли у сховище нічним вивантаженням: наступного дня о 02:00 UTC.
UPDATE raw.payments
SET loaded_at = (payment_date::date + interval '1 day 2 hours') AT TIME ZONE 'UTC';

SELECT 'raw.sales' AS table_name, count(*) AS rows_cnt FROM raw.sales
UNION ALL
SELECT 'raw.payments', count(*) FROM raw.payments;