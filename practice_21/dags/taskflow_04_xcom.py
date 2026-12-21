# Завдання 4 — явний XCom з ключами
import json
from pathlib import Path

from airflow.sdk import dag, task
from datetime import datetime

import requests


@dag(schedule=None, start_date=datetime(2026, 1, 1), catchup=False, tags=["homework"])
def taskflow_04_xcom():

# Вкладка XCom задачі save_rates показує 2 записи: file_path та currencies_cnt:

    # Отримує курси з API НБУ, зберігає у файл і записує шлях та кількість валют в XCom
    @task
    def save_rates(ti=None, logical_date=None):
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
        print(f"Кількість => {len(data)}")
        raw_dir = Path("/opt/airflow/data/raw")
        raw_dir.mkdir(parents=True, exist_ok=True)
        file_path = raw_dir / f"rates_{file_date}.json"
        file_path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")

        ti.xcom_push(key="file_path", value=f"/opt/airflow/data/raw/rates_{file_date}.json")
        ti.xcom_push(key="currencies_cnt", value=len(data))


    # Читає шлях і кількість валют з XCom, перевіряє файл та виводить підсумок
    @task
    def check_file(ti=None):
        file_path = ti.xcom_pull(task_ids="save_rates", key="file_path")
        currencies_cnt = ti.xcom_pull(task_ids="save_rates", key="currencies_cnt")
        if not Path(file_path).exists():
            raise ValueError("Файлу немає")
        if currencies_cnt == 0:
            raise ValueError("Кількість валют дорівнює нулю") 
        
        print(f"Файл {file_path}, валют: {currencies_cnt}")

        
    save_rates() >> check_file()

taskflow_04_xcom()

# Вкладка XCom задачі save_rates показує 2 записи: file_path та currencies_cnt