-- Monthly revenue with month-over-month growth (window function: LAG)
SELECT month,
       orders,
       revenue_cents / 100.0 AS revenue,
       ROUND(100.0 * (revenue_cents - LAG(revenue_cents) OVER (ORDER BY month))
             / LAG(revenue_cents) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly_revenue
ORDER BY month;
