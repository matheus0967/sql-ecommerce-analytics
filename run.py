"""Build the e-commerce analytics database and run every query in queries/.

Usage: python run.py
Uses only the Python standard library (sqlite3). No server, no installs.
"""
import sqlite3
from pathlib import Path

BASE = Path(__file__).parent


def build_db() -> sqlite3.Connection:
    con = sqlite3.connect(":memory:")
    con.executescript((BASE / "schema.sql").read_text())
    con.executescript((BASE / "seed.sql").read_text())
    return con


def main() -> None:
    con = build_db()
    for query_file in sorted((BASE / "queries").glob("*.sql")):
        print(f"\n=== {query_file.name} ===")
        cursor = con.execute(query_file.read_text())
        columns = [d[0] for d in cursor.description]
        print(" | ".join(columns))
        for row in cursor.fetchall():
            print(" | ".join(str(v) for v in row))


if __name__ == "__main__":
    main()
