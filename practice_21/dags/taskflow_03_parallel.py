# Завдання 3 — паралельні задачі

from datetime import datetime

from airflow.sdk import dag, task
import requests


@dag(schedule=None, start_date=datetime(2026, 1 , 1), catchup=False, tags=["homework"])
def taskflow_03_parallel():
    
    # Отримує курс однієї валюти на логічну дату через API НБУ
    @task
    def get_rate(currency: str, logical_date=None): 
        if logical_date is None: 
            raise ValueError("Запуск без логічної дати")

        api_date = logical_date.strftime("%Y%m%d")
        response = requests.get(
            "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange", 
            params={"valcode": currency, "date": api_date, "json": ""}, 
            timeout=10)
        response.raise_for_status()
        data = response.json()
        if not data:
            raise ValueError("API повернув порожній список")
        return {"currency": currency, "rate": data[0]["rate"]}


    # Друкує курси у порядку коду валюти та повертає найдорожчу
    @task
    def summary(rates: list[dict]):
        for item in sorted(rates, key=lambda x: x["currency"]):
            print(f"{item['currency']} {item['rate']}")

        return max(rates, key=lambda x: x["rate"])["currency"]
        

    rates = get_rate.expand(currency=["USD", "EUR", "PLN"])
    summary(rates)

taskflow_03_parallel()
# Кількість екземплярів (Map Index) задачі get_rate: 3 (індекси 0, 1, 2)