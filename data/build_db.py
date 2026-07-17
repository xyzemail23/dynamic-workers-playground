#!/usr/bin/env python3
"""Build agentic_ai.db (SQLite) from agentic_ai_database.csv."""

import csv
import sqlite3
from pathlib import Path

DATA_DIR = Path(__file__).parent
CSV_PATH = DATA_DIR / "agentic_ai_database.csv"
DB_PATH = DATA_DIR / "agentic_ai.db"
SCHEMA_PATH = DATA_DIR / "schema.sql"


def main() -> None:
    DB_PATH.unlink(missing_ok=True)
    conn = sqlite3.connect(DB_PATH)
    conn.executescript(SCHEMA_PATH.read_text())

    with open(CSV_PATH, newline="", encoding="utf-8") as f:
        rows = [
            (r["company_name"], r["website"], r["category"], r["description"])
            for r in csv.DictReader(f)
        ]

    conn.executemany(
        "INSERT INTO agentic_systems (company_name, website, category, description)"
        " VALUES (?, ?, ?, ?)",
        rows,
    )
    conn.commit()

    count = conn.execute("SELECT COUNT(*) FROM agentic_systems").fetchone()[0]
    categories = conn.execute(
        "SELECT COUNT(DISTINCT category) FROM agentic_systems"
    ).fetchone()[0]
    conn.close()
    print(f"Built {DB_PATH.name}: {count} records across {categories} categories")


if __name__ == "__main__":
    main()
