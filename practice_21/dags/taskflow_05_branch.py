# Завдання 5 — розгалуження за зміною курсу

from airflow.sdk import dag, task
from datetime import datetime, timedelta

import requests


@dag(schedule=None, start_date=datetime(2026, 1, 1), catchup=False, tags=["homework"])
def taskflow_05_branch():

    # Повертає зміну курсу USD відносно попереднього календарного дня у відсотках
    @task
    def get_usd_change(logical_date=None):
        if logical_date is None: 
            raise ValueError("Запуск без логічної дати")

        api_date = logical_date.strftime("%Y%m%d")
        response = requests.get(
            "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange", 
            params={"valcode": "USD", "date": api_date, "json": ""}, 
            timeout=10)
        response.raise_for_status()
        data = response.json()
        if not data:
            raise ValueError("API повернув порожній список")

        rate = data[0]["rate"]
        api_previous_date = (logical_date - timedelta(days=1)).strftime("%Y%m%d")
        response = requests.get(
            "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange", 
            params={"valcode": "USD", "date": api_previous_date, "json": ""}, 
            timeout=10)
        response.raise_for_status()
        previous_data = response.json()
        if not previous_data:
            raise ValueError("API повернув порожній список")

        previous_rate = previous_data[0]["rate"]

        return round(((rate - previous_rate) / previous_rate * 100), 2)


    # Обирає гілку залежно від того, чи перевищує зміна курсу 0.5 % за модулем
    @task.branch
    def choose_path(rate: float) -> str:
        return "alert" if abs(rate) > 0.5 else "regular_load"


    # Виводить сповіщення про різку зміну курсу USD
    @task
    def alert():
        print("Курс USD змінився більше ніж на 0.5 %")


    # Виконує звичайне завантаження, коли курс змінився незначно
    @task
    def regular_load():
        print("Звичайне завантаження")


    # Завершальна задача після обох гілок
    @task(trigger_rule="none_failed_min_one_success")
    def finish():
        print("Готово")


    choose_path(get_usd_change()) >> [alert(), regular_load()] >> finish()


taskflow_05_branch()

# Завдання 5.1: стан задачі finish за 2026-10-26 — skipped
# Завдання 5.2:
# - 2026-10-26: виконалася гілка regular_load (finish — success)
# - 2026-10-27: виконалася гілка alert (finish — success)
# - стан невибраної гілки — skipped