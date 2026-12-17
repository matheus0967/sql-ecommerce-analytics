-- Repeat-customer rate and average order value (CTE)
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS orders
    FROM order_totals
    GROUP BY customer_id
)
SELECT COUNT(*)                                            AS buying_customers,
       SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)        AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 1)
                                                           AS repeat_rate_pct,
       (SELECT ROUND(AVG(total_cents)/100.0, 2) FROM order_totals)
                                                           AS avg_order_value
FROM per_customer;
