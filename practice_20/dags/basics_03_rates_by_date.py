# Завдання 3 — курси за логічну дату
from datetime import datetime
import json

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator
from airflow.providers.standard.operators.python import PythonOperator


def print_rates(path):
    with open(path) as f:
        data = json.load(f)
    for item in data:
        if item["cc"] in ("USD", "EUR"):
            print(item["cc"], item["rate"], item["exchangedate"])


with DAG(
    dag_id="basics_03_rates_by_date",
    start_date=datetime(2026, 1, 1),
    schedule=None,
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
