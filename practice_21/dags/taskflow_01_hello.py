# Завдання 1 — привітальний DAG на TaskFlow

from datetime import datetime
from airflow.sdk import dag, task

@dag(schedule=None,start_date=datetime(2026, 1, 1), catchup=False, tags=["homework"])
def taskflow_01_hello():
# Ключ XCom за замовчуванням для результату задачі get_name: return_value:

    # Повертає назву проєкту
    @task
    def get_name():
        return "Data Lab"


    # Приймає назву проєкту та виводить привітання
    @task
    def say_hello(name: str):
        print(f"Привіт, {name}!")

    say_hello(get_name())

taskflow_01_hello()
# Ключ XCom за замовчуванням для результату задачі get_name: return_value