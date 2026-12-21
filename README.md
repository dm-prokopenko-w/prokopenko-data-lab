# prokopenko-data-lab

python -m venv .venv
.\.venv\Scripts\Activate.ps1

python -m pip install duckdb==2.0.1
python -c "import duckdb; con = duckdb.connect(); con.sql('INSTALL ducklake'); print('DuckLake готов')"

python -m pip install dbt-postgres
$env:DBT_PASSWORD = ""
dbt deps

New-Item -ItemType Directory -Force 'D:\DE\Data-lab\prokopenko-data-lab\practice_20' | Out-Null; Invoke-WebRequest -Uri 'https://airflow.apache.org/docs/apache-airflow/stable/docker-compose.yaml' -OutFile 'D:\DE\Data-lab\prokopenko-data-lab\practice_20\docker-compose.yaml'


docker compose up -d
docker compose ps

python -m pip install apache-airflow apache-airflow-providers-standard
pip install apache-airflow-providers-http