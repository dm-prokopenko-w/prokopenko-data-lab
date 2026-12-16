# Завдання 4 — щоденний розклад і backfill
from datetime import datetime, timezone
import json

from airflow.sdk import DAG, CronDataIntervalTimetable
from airflow.providers.standard.operators.bash import BashOperator
from airflow.providers.standard.operators.python import PythonOperator


def print_rates(path):
    with open(path) as f:
        data = json.load(f)
    for item in data:
        if item["cc"] in ("USD", "EUR"):
            print(item["cc"], item["rate"], item["exchangedate"])


with DAG(
    dag_id="basics_04_daily_rates",
    start_date=datetime(2026, 10, 1, tzinfo=timezone.utc),
    schedule=CronDataIntervalTimetable("0 0 * * *", timezone="UTC"),
    catchup=False,
):
    # Завантажує курси за логічну дату у файл.
    download_rates = BashOperator(
        task_id="download_rates",
        bash_command='curl -s "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?date={{ ds_nodash }}&json" -o /opt/airflow/data/rates_{{ ds }}.json',
    )

    # Виводить курси USD та EUR із завантаженого файлу.
    print_rates_task = PythonOperator(
        task_id="print_rates",
        python_callable=print_rates,
        op_kwargs={"path": "/opt/airflow/data/rates_{{ ds }}.json"},
    )

    download_rates >> print_rates_task


# Файлів за 2026-10-01 у data: 1
# Backfill створив 31 запуск.
# Запусків за 2026-10-15 у Grid після Clear: 1.
