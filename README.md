# E-Commerce SQL Analysis | MySQL

A portfolio project using MySQL to explore e-commerce orders, customers, and products through SQL.

## Project objectives
- Answer 15 business questions using joins, subqueries, CTEs, aggregations, and window functions.
- Analyze monthly revenue, order volume, average order value (AOV), and customer activity.
- Calculate repeat-customer and month-over-month retention-style metrics.

## Dataset
This repository includes a **synthetic sample dataset** generated for portfolio practice:
- `dataset/customers.csv` — customer profile and region
- `dataset/products.csv` — product catalog and unit prices
- `dataset/orders.csv` — order date and status
- `dataset/order_items.csv` — products and quantities per order

The sample is not real company data. Revenue queries exclude cancelled and returned orders unless stated otherwise.

## Repository structure
```text
ecommerce-sql-analysis/
├── README.md
├── dataset/
│   ├── customers.csv
│   ├── products.csv
│   ├── orders.csv
│   └── order_items.csv
├── sql/
│   ├── 01_schema.sql
│   ├── 02_data_analysis.sql
│   └── 03_business_questions.sql
└── outputs/
    └── query_results/
```

## How to run
1. Install MySQL 8.0 or later.
2. Run `sql/01_schema.sql` to create the database and tables.
3. Import the four CSV files into their matching tables using MySQL Workbench's Table Data Import Wizard.
4. Run `sql/02_data_analysis.sql`, then `sql/03_business_questions.sql`.

## Key SQL skills
`INNER JOIN`, `LEFT JOIN`, subqueries, CTEs, `GROUP BY`, `CASE`, `DATE_FORMAT`, `LAG`, `ROW_NUMBER`, and window aggregates.

## Business questions
1. What is total net revenue?
2. How many valid orders were placed?
3. What is the average order value?
4. Which products generate the most revenue?
5. Which categories generate the most revenue?
6. Which customers have the highest lifetime spend?
7. Which regions generate the most revenue?
8. What is monthly revenue?
9. How many orders are placed each month?
10. Which customers have placed more than one valid order?
11. What is the average number of items per order?
12. Which products have never been ordered?
13. What is each customer's most recent order?
14. What is month-over-month revenue change?
15. What is the monthly returning-customer rate?

## Metric notes
- **Net revenue** is calculated as `quantity * unit_price` for Delivered and Shipped orders.
- **AOV** is net revenue divided by the number of valid orders.
- **Monthly returning-customer rate** is the number of customers active in the current month who were also active in the immediately previous calendar month, divided by current-month active customers. This is a month-to-month repeat activity metric, not a cohort-based retention curve.

## Author
Add your name and portfolio links here.
