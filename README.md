# SQL E-Commerce Analytics

A complete SQL analytics project: a normalized e-commerce database with
constraints, indexes, views, and six business queries using CTEs and window
functions (`LAG`, `RANK`, `PARTITION BY`).

Runs anywhere with zero installs — the demo uses Python's built-in `sqlite3`.
The SQL is standard enough to port to PostgreSQL/MySQL with minor changes
(`strftime`/`julianday` are the SQLite-specific parts).

## Run it

```bash
python run.py                          # build the DB and run all 6 queries
python -m unittest discover -s tests   # 9 tests
```

## What's inside

| File | What it shows |
|---|---|
| `schema.sql` | 4 tables, primary/foreign keys, `UNIQUE`, `CHECK` constraints, indexes, 3 views |
| `seed.sql` | Deterministic data: 30 customers, 12 products, 120 orders (seed 42) |
| `queries/01_monthly_revenue_growth.sql` | Month-over-month growth with `LAG` |
| `queries/02_top_customers.sql` | Top 10 by lifetime value with `RANK` |
| `queries/03_category_revenue.sql` | Category revenue share |
| `queries/04_repeat_customers.sql` | Repeat rate + average order value (CTE) |
| `queries/05_churn_risk.sql` | Customers inactive for 90+ days |
| `queries/06_best_sellers.sql` | Best sellers ranked inside each category |

## Design decisions

- **Money in cents** (`price_cents INTEGER`) — no floating-point rounding errors.
- **Revenue counts completed orders only** — cancelled/refunded orders exist in
  the data on purpose, and every revenue view filters them out.
- **Constraints do the validation** — duplicate emails, negative prices, invalid
  order statuses, and orphan orders are rejected by the database itself (all
  covered by tests).
- **Views as the semantic layer** — `order_totals`, `customer_lifetime_value`,
  and `monthly_revenue` are defined once and reused by every query.

## Sample results (seed data)

- Total completed revenue: **262,686.00** across 102 completed orders
- Repeat-customer rate: **89.3%**, average order value **2,575.35**
- Top category: **Components** with 50.1% of revenue
- 12 customers flagged as churn risk (no order in 90+ days)

## Tests

9 tests verify seed counts, constraint rejection (duplicate email, negative
price, invalid status, broken foreign key), that revenue excludes
cancelled/refunded orders, that monthly revenue reconciles with order totals,
that category shares sum to 100%, and that every query runs and returns rows.

## License

MIT — see [LICENSE](LICENSE).
