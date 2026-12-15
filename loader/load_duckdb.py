#!/usr/bin/env python3
"""
Load data/raw/*.jsonl into the DuckDB warehouse as schema `raw` (full refresh).

    python loader/load_duckdb.py            # uses $DUCKDB_PATH or openstax.duckdb
"""
import os
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent


def main():
    db = os.environ.get("DUCKDB_PATH", str(ROOT / "openstax.duckdb"))
    raw = ROOT / "data" / "raw"
    con = duckdb.connect(db)
    con.execute("create schema if not exists raw")
    for f in sorted(raw.glob("*.jsonl")):
        table = f.stem
        if f.stat().st_size == 0:
            print(f"raw.{table:15} skipped (no rows extracted)")
            continue
        con.execute(f"create or replace table raw.{table} as "
                    f"select * from read_json_auto(?, format='newline_delimited', sample_size=-1)", [str(f)])
        n = con.execute(f"select count(*) from raw.{table}").fetchone()[0]
        print(f"raw.{table:15} {n:7,} rows")
    con.close()


if __name__ == "__main__":
    main()
