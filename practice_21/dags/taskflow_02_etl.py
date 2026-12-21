# Завдання 2 — extract, transform, load

import csv
from datetime import datetime
import json
from pathlib import Path
from airflow.sdk import dag, task
import requests

@dag(schedule=None, start_date=datetime(2026, 1, 1), catchup=False, tags=["homework"])
def taskflow_02_etl():

    @task
    def extract(logical_date=None):
        if logical_date is None:
            raise ValueError("Запуск без логічної дати")

        api_date = logical_date.strftime("%Y%m%d")
        file_date = logical_date.strftime("%Y-%m-%d") 

        response = requests.get(
            "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange",
            params={"date": api_date, "json": ""},
            timeout=10,
        )
        response.raise_for_status()
        data = response.json()
        if not data:
            raise ValueError("API повернув порожній список")

        raw_dir = Path("/opt/airflow/data/raw")
        raw_dir.mkdir(parents=True, exist_ok=True)
        file_path = raw_dir / f"rates_{file_date}.json"
        file_path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
        return str(file_path)


    @task
    def transform(file_path: str):
        data = json.loads(Path(file_path).read_text(encoding="utf-8"))
        rates = {item["cc"]: item["rate"] for item in data}
        rate_date = datetime.strptime(data[0]["exchangedate"], "%d.%m.%Y").strftime("%Y-%m-%d")
        return {
            "rate_date": rate_date,
            "USD": rates["USD"],
            "EUR": rates["EUR"],
        }


    @task
    def load(summary: dict):
        rate_date = summary["rate_date"]
        out_path = Path(f"/opt/airflow/data/usd_eur_{rate_date}.csv")
        out_path.parent.mkdir(parents=True, exist_ok=True)

        with out_path.open("w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(["rate_date", "currency", "rate"])
            for currency in sorted(["USD", "EUR"]):
                writer.writerow([rate_date, currency, summary[currency]])




    load(transform(extract()))

taskflow_02_etl()