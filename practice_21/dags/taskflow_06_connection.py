
# Завдання 6 — підключення та сповіщення про збій
from airflow.sdk import dag, task
from datetime import datetime, timedelta

from airflow.providers.http.hooks.http import HttpHook

def notify_failure(context):
    task_id  = context["ti"].task_id
    print(f"Сповіщення: задача {task_id} завершилася помилкою")


@dag(schedule=None, start_date=datetime(2026, 1, 1), catchup=False, tags=["homework"], 
     default_args={
         "retries": 2, 
         "retry_delay": timedelta(seconds=10), 
         "execution_timeout": timedelta(minutes=1),
         "on_failure_callback": notify_failure})
def taskflow_06_connection():
    # Отримання курсу USD через HTTP-підключення nbu_api
    @task
    def get_usd_rate(logical_date=None):
        api_date = logical_date.strftime("%Y%m%d")
        hook = HttpHook(method="GET", http_conn_id="nbu_api")
        response = hook.run(
            endpoint="/NBUStatService/v1/statdirectory/exchange",
            data={"valcode": "USD", "date": api_date, "json": ""},
        )

        rates = response.json()
        rate = rates[0]["rate"]
        print(f"USD {rate}")
        return rate


    get_usd_rate()


taskflow_06_connection()

# Спроба з повідомленням "Сповіщення": 3
# Чи є nbu_api в Admin -> Connections: ні