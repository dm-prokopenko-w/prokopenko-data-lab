# Завдання 1 — привітальний DAG
from datetime import datetime

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator
from airflow.providers.standard.operators.python import PythonOperator

def print_period():
    print(f"Привіт від Python")


with DAG(
    dag_id="basics_01_hello",
    start_date=datetime(2026, 1, 1),
    schedule=None,
):
    # Виводить привітання від Bash.
    say_hello_bash = BashOperator(
        task_id="say_hello_bash",
        bash_command="echo 'Привіт від Bash'",
    )

    # Виводить привітання від Python.
    say_hello_python  = PythonOperator(
        task_id="say_hello_python",
        python_callable=print_period,
    )


    say_hello_bash >> say_hello_python 


# Run Type: manual
