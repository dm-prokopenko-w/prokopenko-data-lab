# Завдання 2 — оператори і граф
from datetime import datetime

from airflow.sdk import DAG, chain
from airflow.providers.standard.operators.bash import BashOperator
from airflow.providers.standard.operators.python import PythonOperator
from airflow.providers.standard.operators.empty import EmptyOperator

def print_report():
    print("Сервер і API перевірено.")


with DAG(
    dag_id="basics_02_graph",
    start_date=datetime(2026, 1, 1),
    schedule=None,
):
    # Позначає початок графа задач.
    start = EmptyOperator(task_id="start")

    # Виводить поточну дату.
    show_date = BashOperator(
        task_id="show_date",
        bash_command="date",
    )

    # Перевіряє доступність API НБУ.
    check_api = BashOperator(
        task_id="check_api",
        bash_command='curl -s -o /dev/null -w "%{http_code}" "https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?json"',
    )

    # Повідомляє, що сервер і API перевірено.
    report = PythonOperator(
        task_id="report",
        python_callable=print_report
    )

    # Позначає завершення графа задач.
    finish = EmptyOperator(task_id="finish")

    chain(start, [show_date, check_api], report, finish)


# Код відповіді API НБУ: 200.
