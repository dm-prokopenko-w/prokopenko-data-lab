# prokopenko-data-lab

python -m venv .venv
.\.venv\Scripts\Activate.ps1

python -m pip install duckdb==2.0.1
python -c "import duckdb; con = duckdb.connect(); con.sql('INSTALL ducklake'); print('DuckLake готов')"

python -m pip install dbt-postgres
$env:DBT_PASSWORD = ""
dbt deps