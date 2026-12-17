-- Top 10 customers by lifetime value, with rank (window function: RANK)
SELECT RANK() OVER (ORDER BY lifetime_value_cents DESC) AS rank,
       name, country, completed_orders,
       lifetime_value_cents / 100.0 AS lifetime_value,
       last_order_date
FROM customer_lifetime_value
ORDER BY lifetime_value_cents DESC
LIMIT 10;
