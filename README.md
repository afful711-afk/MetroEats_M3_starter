# MetroEats Milestone 3 — learning starter
This is a scaffold, not a completed submission. Confirm DuckDB is acceptable to your instructor. From the extracted folder in PowerShell:

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe load_raw.py
.\.venv\Scripts\dbt.exe debug --profiles-dir .
.\.venv\Scripts\dbt.exe run --profiles-dir .
.\.venv\Scripts\dbt.exe test --profiles-dir .
```

Only the customer staging model and three sample tests are implemented. Complete remaining models, snapshot, tests, DDL, ERD, queries and personal reasoning using the worksheet. Do not publish raw customer data; data/ is ignored by Git. No instructor-only materials are included. The dbt commands have not been executed in the authoring environment. The CSV frequency export was independently calculated with pandas. 
