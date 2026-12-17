-- Revenue and units by product category (completed orders only)
SELECT p.category,
       SUM(oi.quantity)                          AS units_sold,
       SUM(oi.quantity * oi.unit_price_cents)/100.0 AS revenue,
       ROUND(100.0 * SUM(oi.quantity * oi.unit_price_cents)
             / (SELECT SUM(total_cents) FROM order_totals), 1) AS revenue_share_pct
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id AND o.status = 'completed'
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;
