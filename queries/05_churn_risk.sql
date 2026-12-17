-- Customers who bought before but not in the last 90 days of the dataset (churn risk)
SELECT name, country, completed_orders,
       lifetime_value_cents / 100.0 AS lifetime_value,
       last_order_date,
       CAST(julianday((SELECT MAX(order_date) FROM orders))
            - julianday(last_order_date) AS INTEGER) AS days_since_last_order
FROM customer_lifetime_value
WHERE completed_orders > 0
  AND days_since_last_order > 90
ORDER BY lifetime_value_cents DESC;
