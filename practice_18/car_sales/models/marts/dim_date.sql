WITH days AS(
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2026-01-01' as date)",
        end_date="cast('2027-01-01' as date)"
    ) }}
)
SELECT d.date_day::date AS date_day ,
    EXTRACT(YEAR FROM d.date_day)::integer AS year,
    EXTRACT(MONTH FROM d.date_day::date)::integer AS month,
    EXTRACT(ISODOW FROM d.date_day)::integer AS day_of_week,
    EXTRACT(ISODOW FROM d.date_day) IN (6, 7) AS is_weekend
FROM days d