USE ecommerce_analysis;

-- Shared definition: valid orders are Delivered or Shipped.

-- 1. Total net revenue
SELECT ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_net_revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Shipped');

-- 2. Number of valid orders
SELECT COUNT(*) AS valid_order_count
FROM orders WHERE status IN ('Delivered', 'Shipped');

-- 3. Average order value
WITH order_totals AS (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY o.order_id
)
SELECT ROUND(AVG(revenue), 2) AS average_order_value FROM order_totals;

-- 4. Top 10 products by revenue
SELECT p.product_name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC LIMIT 10;

-- 5. Revenue by category
SELECT p.category, SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY p.category ORDER BY revenue DESC;

-- 6. Top 10 customers by lifetime spend
SELECT c.customer_id, c.customer_name,
       SUM(oi.quantity * oi.unit_price) AS lifetime_spend
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY c.customer_id, c.customer_name
ORDER BY lifetime_spend DESC LIMIT 10;

-- 7. Revenue by customer region
SELECT c.region, SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY c.region ORDER BY revenue DESC;

-- 8. Monthly revenue
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY order_month;

-- 9. Monthly valid order count
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count
FROM orders WHERE status IN ('Delivered', 'Shipped')
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 10. Customers with more than one valid order
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS order_count
FROM customers c JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY order_count DESC;

-- 11. Average number of items per valid order
WITH items_per_order AS (
    SELECT o.order_id, SUM(oi.quantity) AS item_count
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY o.order_id
)
SELECT ROUND(AVG(item_count), 2) AS avg_items_per_order
FROM items_per_order;

-- 12. Products never ordered in a valid order
SELECT p.product_id, p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE oi.product_id = p.product_id
      AND o.status IN ('Delivered', 'Shipped')
);

-- 13. Most recent valid order per customer
WITH ranked_orders AS (
    SELECT o.customer_id, o.order_id, o.order_date,
           ROW_NUMBER() OVER (
               PARTITION BY o.customer_id ORDER BY o.order_date DESC, o.order_id DESC
           ) AS rn
    FROM orders o
    WHERE o.status IN ('Delivered', 'Shipped')
)
SELECT c.customer_name, r.order_id, r.order_date
FROM ranked_orders r JOIN customers c ON c.customer_id = r.customer_id
WHERE r.rn = 1;

-- 14. Month-over-month revenue change
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
),
compared AS (
    SELECT month_start, revenue,
           LAG(revenue) OVER (ORDER BY month_start) AS prior_month_revenue
    FROM monthly
)
SELECT month_start, revenue, prior_month_revenue,
       ROUND(revenue - prior_month_revenue, 2) AS revenue_change,
       ROUND(100 * (revenue - prior_month_revenue) /
             NULLIF(prior_month_revenue, 0), 2) AS mom_growth_pct
FROM compared ORDER BY month_start;

-- 15. Monthly returning-customer rate (also shown in 02_data_analysis.sql)
WITH monthly_customers AS (
    SELECT DISTINCT DATE_FORMAT(order_date, '%Y-%m-01') AS month_start,
           customer_id
    FROM orders WHERE status IN ('Delivered', 'Shipped')
),
activity AS (
    SELECT month_start, customer_id,
           LAG(month_start) OVER (PARTITION BY customer_id ORDER BY month_start) AS prior_active_month
    FROM monthly_customers
)
SELECT month_start,
       COUNT(*) AS active_customers,
       SUM(prior_active_month = DATE_FORMAT(
           DATE_SUB(STR_TO_DATE(month_start, '%Y-%m-%d'), INTERVAL 1 MONTH),
           '%Y-%m-01'
       )) AS returning_customers,
       ROUND(100.0 * SUM(prior_active_month = DATE_FORMAT(
           DATE_SUB(STR_TO_DATE(month_start, '%Y-%m-%d'), INTERVAL 1 MONTH),
           '%Y-%m-01'
       )) / NULLIF(COUNT(*), 0), 2) AS returning_customer_rate_pct
FROM activity
GROUP BY month_start ORDER BY month_start;
