-- Best-selling products by revenue, ranked inside each category (PARTITION BY)
SELECT category, name, units_sold, revenue,
       RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
FROM (
    SELECT p.category, p.name,
           SUM(oi.quantity) AS units_sold,
           SUM(oi.quantity * oi.unit_price_cents)/100.0 AS revenue
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id AND o.status = 'completed'
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.name
)
ORDER BY category, rank_in_category;
