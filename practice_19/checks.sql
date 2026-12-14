-- Завдання 1
-- PASS=15, TOTAL=15


-- Завдання 2
-- TOTAL=3, всі тести пройшли: так


-- Завдання 3.1
INSERT INTO raw.payments (payment_id, sale_id, payment_date, amount, payment_kind,
                          customer_id, customer_name, customer_city, showroom, brand, model)
VALUES ('5',    '10005', '2026-01-06', '80000',  'deposit', '2005', 'Анна Марченко',  'Одеса', 'Одеса', 'Hyundai', 'Tucson'),   -- повтор платежу 5
       ('1001', '10058', '2026-06-30', '20000',  'cash',    '2058', 'Олег Клименко',  'Київ',  'Київ',  'Kia',     'Sportage'), -- невідомий вид платежу
       ('1002', '10040', '2026-06-30', '-50000', 'balance', '2040', 'Тетяна Романюк', 'Одеса', 'Одеса', 'Renault', 'Duster');   -- відʼємна сума

-- fct_sales: SKIP
-- dim_date: OK


-- Завдання 3.2
-- fct_payments: SKIP
-- WARN=1, ERROR=2


-- Завдання 3.3
DELETE FROM raw.payments
WHERE (payment_id = '5' AND loaded_at >= '2026-01-08')
    OR payment_id IN ('1001', '1002');


-- ERROR=0, SKIP=0

-- Завдання 4.1
-- Статус перевірки свіжості на навчальних даних: ERROR STALE

-- Завдання 4.2
-- Для тимчасової колонки revenue_uah mismatch_reason: missing in contract (після перевірки назву revenue повернено, модель будується без помилок)

-- Завдання 5
-- Раніше виконався: unit test
-- ERROR=0, SKIP=0