USE ecommerce_analysis;

-- Revenue analysis includes Delivered and Shipped orders.
WITH valid_order_revenue AS (
    SELECT o.order_id, o.customer_id, o.order_date,
           SUM(oi.quantity * oi.unit_price) AS order_revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY o.order_id, o.customer_id, o.order_date
)
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    SUM(order_revenue) AS monthly_revenue,
    COUNT(*) AS valid_orders,
    ROUND(SUM(order_revenue) / NULLIF(COUNT(*), 0), 2) AS average_order_value
FROM valid_order_revenue
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- Monthly revenue with month-over-month change.
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
)
SELECT month_start, revenue,
       LAG(revenue) OVER (ORDER BY month_start) AS previous_month_revenue,
       ROUND(
           100 * (revenue - LAG(revenue) OVER (ORDER BY month_start))
           / NULLIF(LAG(revenue) OVER (ORDER BY month_start), 0), 2
       ) AS mom_growth_percent
FROM monthly_revenue
ORDER BY month_start;

-- Monthly returning-customer rate: active this month and previous month.
WITH monthly_customers AS (
    SELECT DISTINCT DATE_FORMAT(order_date, '%Y-%m-01') AS month_start,
           customer_id
    FROM orders
    WHERE status IN ('Delivered', 'Shipped')
),
customer_activity AS (
    SELECT month_start, customer_id,
           LAG(month_start) OVER (PARTITION BY customer_id ORDER BY month_start) AS previous_active_month
    FROM monthly_customers
)
SELECT month_start,
       COUNT(*) AS active_customers,
       SUM(previous_active_month = DATE_FORMAT(
           DATE_SUB(STR_TO_DATE(month_start, '%Y-%m-%d'), INTERVAL 1 MONTH),
           '%Y-%m-01'
       )) AS returning_from_previous_month,
       ROUND(
           100.0 * SUM(previous_active_month = DATE_FORMAT(
               DATE_SUB(STR_TO_DATE(month_start, '%Y-%m-%d'), INTERVAL 1 MONTH),
               '%Y-%m-01'
           )) / NULLIF(COUNT(*), 0), 2
       ) AS monthly_returning_customer_rate_pct
FROM customer_activity
GROUP BY month_start
ORDER BY month_start;
