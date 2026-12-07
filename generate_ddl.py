import duckdb
from pathlib import Path

con = duckdb.connect("metroeats.duckdb", read_only=True)

tables = [
    "dim_customer",
    "dim_restaurant",
    "dim_driver",
    "dim_menu_item",
    "dim_date",
    "fct_orders",
    "fct_order_lines"
]

ddl = []

for table in tables:
    rows = con.execute("""
        SELECT table_name, sql
        FROM duckdb_tables()
        WHERE table_name = ?
    """, [table]).fetchall()

    if rows:
        for name, sql in rows:
            ddl.append("-- Table: " + name)
            ddl.append(sql)
            ddl.append("")
        print(table + ": DDL generated")
    else:
        print(table + ": Physical table not found")

Path("sql/dimensional_schema_ddl.sql").write_text(
    "\n".join(ddl), encoding="utf-8"
)

con.close()
print("DDL export completed.")
