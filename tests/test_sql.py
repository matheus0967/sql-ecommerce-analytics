import sqlite3
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from run import build_db, BASE


class TestSchemaAndSeed(unittest.TestCase):
    def setUp(self):
        self.con = build_db()

    def test_seed_counts(self):
        self.assertEqual(self.con.execute("SELECT COUNT(*) FROM customers").fetchone()[0], 30)
        self.assertEqual(self.con.execute("SELECT COUNT(*) FROM products").fetchone()[0], 12)
        self.assertEqual(self.con.execute("SELECT COUNT(*) FROM orders").fetchone()[0], 120)

    def test_duplicate_email_rejected(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.con.execute(
                "INSERT INTO customers VALUES (99,'X','customer1@example.com','Brazil','2026-01-01')")

    def test_negative_price_rejected(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.con.execute("INSERT INTO products VALUES (99,'Bad','Misc',-100)")

    def test_invalid_status_rejected(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.con.execute("INSERT INTO orders VALUES (999,1,'2026-01-01','shipped-ish')")

    def test_foreign_key_enforced(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.con.execute("INSERT INTO orders VALUES (998,777,'2026-01-01','completed')")

    def test_revenue_only_counts_completed(self):
        completed = self.con.execute(
            "SELECT COUNT(*) FROM orders WHERE status='completed'").fetchone()[0]
        in_view = self.con.execute("SELECT COUNT(*) FROM order_totals").fetchone()[0]
        self.assertEqual(completed, in_view)

    def test_monthly_revenue_matches_order_totals(self):
        monthly = self.con.execute("SELECT SUM(revenue_cents) FROM monthly_revenue").fetchone()[0]
        totals = self.con.execute("SELECT SUM(total_cents) FROM order_totals").fetchone()[0]
        self.assertEqual(monthly, totals)

    def test_category_shares_sum_to_100(self):
        rows = self.con.execute((BASE / "queries/03_category_revenue.sql").read_text()).fetchall()
        self.assertAlmostEqual(sum(r[3] for r in rows), 100.0, delta=0.5)

    def test_every_query_runs_and_returns_rows(self):
        for query_file in sorted((BASE / "queries").glob("*.sql")):
            rows = self.con.execute(query_file.read_text()).fetchall()
            self.assertGreater(len(rows), 0, query_file.name)


if __name__ == "__main__":
    unittest.main()
