-- E-commerce analytics database schema (SQLite dialect, portable to PostgreSQL/MySQL with minor changes)
PRAGMA foreign_keys = ON;

CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    email         TEXT NOT NULL UNIQUE,
    country       TEXT NOT NULL,
    signup_date   TEXT NOT NULL CHECK (signup_date >= '2020-01-01')
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    category      TEXT NOT NULL,
    price_cents   INTEGER NOT NULL CHECK (price_cents > 0)
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date    TEXT NOT NULL,
    status        TEXT NOT NULL CHECK (status IN ('completed','cancelled','refunded'))
);

CREATE TABLE order_items (
    order_id      INTEGER NOT NULL REFERENCES orders(order_id),
    product_id    INTEGER NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents > 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_orders_date_status   ON orders(order_date, status);
CREATE INDEX idx_items_product        ON order_items(product_id);

-- Revenue only counts completed orders. Money is stored in cents to avoid float errors.
CREATE VIEW order_totals AS
SELECT o.order_id, o.customer_id, o.order_date,
       SUM(oi.quantity * oi.unit_price_cents) AS total_cents
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY o.order_id, o.customer_id, o.order_date;

CREATE VIEW customer_lifetime_value AS
SELECT c.customer_id, c.name, c.country,
       COUNT(ot.order_id)              AS completed_orders,
       COALESCE(SUM(ot.total_cents),0) AS lifetime_value_cents,
       MAX(ot.order_date)              AS last_order_date
FROM customers c
LEFT JOIN order_totals ot ON ot.customer_id = c.customer_id
GROUP BY c.customer_id, c.name, c.country;

CREATE VIEW monthly_revenue AS
SELECT strftime('%Y-%m', order_date) AS month,
       COUNT(*)                      AS orders,
       SUM(total_cents)              AS revenue_cents
FROM order_totals
GROUP BY month;
