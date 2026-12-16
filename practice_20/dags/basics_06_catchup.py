# Завдання 6
from datetime import datetime, timezone
from airflow.sdk import DAG, CronDataIntervalTimetable
from airflow.providers.standard.operators.bash import BashOperator


with DAG(
    dag_id="basics_06_catchup",
    start_date=datetime(2026, 10, 1, tzinfo=timezone.utc),
    end_date=datetime(2026, 10, 5, tzinfo=timezone.utc),
    schedule=CronDataIntervalTimetable("0 0 * * *", timezone="UTC"),
    catchup=True,
):
    # Виводить логічну дату обробки для кожного запуску DAG.
    process_day = BashOperator(
        task_id="process_day",
        bash_command='echo "Обробка {{ ds }}"',
    )


# Планувальник створив 4 запуски: перший — 2026-10-01, останній — 2026-10-04.
