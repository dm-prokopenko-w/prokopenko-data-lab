# Завдання 5 — повтори і стани задач
from datetime import datetime, timedelta, timezone
import requests

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator
from airflow.providers.standard.operators.python import PythonOperator


def check_rates(valcode, date):
    url = "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange"
    response = requests.get(
        url,
        params={"valcode": valcode, "date": date, "json": ""},
        timeout=10,
    )
    response.raise_for_status()

    data = response.json()
    if not data:
        raise ValueError(f"Курс для {valcode} на {date} не найден")

    for item in data:
        print(item["cc"], item["rate"])


with DAG(
    dag_id="basics_05_retries",
    start_date=datetime(2026, 10, 1, tzinfo=timezone.utc),
    schedule=None,
    catchup=False,
):
    # Перевіряє наявність курсу валюти на задану дату.
    check_rates = PythonOperator(
        task_id="check_rates",
        python_callable=check_rates,
        op_kwargs={"valcode": "USD", "date": "{{ ds_nodash }}"},
        retries=2,
        retry_delay=timedelta(seconds=15)
    )

    # Повідомляє про успішне отримання курсу.
    notify_ok = BashOperator(
        task_id="notify_ok",
        bash_command='echo "Курс отримано"',
    )

    check_rates >> notify_ok


# Завдання 5.1: check_rates виконала 3 спроби; notify_ok — upstream_failed.
# Завдання 5.2: check_rates завершилася успішно з Try Number 4.
