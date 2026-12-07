from pathlib import Path
import duckdb
import csv

root = Path(__file__).resolve().parent
con = duckdb.connect(str(root / "metroeats.duckdb"))
con.execute("create schema if not exists raw")
for name in ("customers", "restaurants", "drivers", "menu_items", "orders"):
    path = root / "data" / f"fp_{name}.csv"
    with path.open(encoding="utf-8-sig", newline="") as f:
        reader = csv.reader(f)
        columns = next(reader)
        rows = list(reader)
    definitions = ", ".join(f'"{c}" VARCHAR' for c in columns)
    con.execute(f"create or replace table raw.fp_{name} (source_row_id BIGINT, {definitions})")
    placeholders = ", ".join(["?"] * (len(columns) + 1))
    con.executemany(f"insert into raw.fp_{name} values ({placeholders})", [(i, *[v if v != "" else None for v in row]) for i, row in enumerate(rows, 1)])
    print(name, con.execute(f"select count(*) from raw.fp_{name}").fetchone()[0])
con.close()
