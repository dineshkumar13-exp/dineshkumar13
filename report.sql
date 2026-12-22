-- ============================================================================
-- WEEK 4: Executive Business Report Queries (report.sql)
-- Reuses Week 3 views: monthly_revenue, customer_summary
-- ============================================================================

-- Q1. What are the top 5 products by total revenue?
SELECT
    p.Product_Id,
    p.product_name,
    p.product_category,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS total_revenue
FROM PRODUCTS p
INNER JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
GROUP BY p.Product_Id, p.product_name, p.product_category
ORDER BY total_revenue DESC
LIMIT 5;

-- Q2. Which month had the highest revenue and order volume? (Reuses monthly_revenue)
SELECT
    order_month,
    total_orders,
    total_units_sold,
    total_revenue
FROM monthly_revenue
ORDER BY total_revenue DESC
LIMIT 3;

-- Q3. What is our repeat-customer rate (customers with 2+ orders)? (Reuses customer_summary)
SELECT
    COUNT(*) AS active_customers,
    SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_customer_rate_pct
FROM customer_summary;

-- Q4. How much revenue and share (%) does each product category generate?
SELECT
    p.product_category,
    COUNT(DISTINCT oi.order_id) AS orders_with_category,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS category_revenue,
    ROUND(
        100.0 * SUM(oi.quantity * oi.Unit_price) /
        (SELECT SUM(quantity * Unit_price) FROM ORDER_ITEM),
        2
    ) AS revenue_share_pct
FROM PRODUCTS p
INNER JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
GROUP BY p.product_category
ORDER BY category_revenue DESC;

-- Q5. Which top 5 cities generate the most revenue and highest AOV? (Reuses customer_summary)
SELECT
    city,
    COUNT(*) AS customers_count,
    SUM(total_orders) AS total_orders,
    ROUND(SUM(total_spend), 2) AS total_revenue,
    ROUND(SUM(total_spend) / SUM(total_orders), 2) AS avg_order_value
FROM customer_summary
GROUP BY city
ORDER BY total_revenue DESC
LIMIT 5;

-- Q6. What are our overall Average Order Value (AOV) and average items per order?
SELECT
    COUNT(DISTINCT o.Order_Id) AS total_orders,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS total_revenue,
    ROUND(1.0 * SUM(oi.quantity) / COUNT(DISTINCT o.Order_Id), 2) AS avg_units_per_order,
    ROUND(SUM(oi.quantity * oi.Unit_price) / COUNT(DISTINCT o.Order_Id), 2) AS avg_order_value
FROM ORDERS o
INNER JOIN ORDER_ITEM oi ON o.Order_Id = oi.order_id;

-- Q7. Who are our top 5 highest-spending VIP customers? (Reuses customer_summary)
SELECT
    Customer_Id,
    customer_name,
    city,
    total_orders,
    total_spend,
    avg_order_value,
    first_order_date,
    last_order_date
FROM customer_summary
ORDER BY total_spend DESC
LIMIT 5;

-- Q8. Which products have never been ordered (dead-stock candidates)?
SELECT
    p.Product_Id,
    p.product_name,
    p.product_category,
    p.product_price
FROM PRODUCTS p
LEFT JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
WHERE oi.Order_Item_Id IS NULL;

-- Q9. Which day of the week brings in the most orders and revenue?
SELECT
    CASE CAST(strftime('%w', o.order_date) AS INTEGER)
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_of_week,
    COUNT(DISTINCT o.Order_Id) AS total_orders,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS total_revenue
FROM ORDERS o
INNER JOIN ORDER_ITEM oi ON o.Order_Id = oi.order_id
GROUP BY strftime('%w', o.order_date)
ORDER BY total_revenue DESC;

-- Q10 (Stretch Goal). Month-over-month revenue growth (%) using LAG()
SELECT
    order_month,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(total_revenue - LAG(total_revenue) OVER (ORDER BY order_month), 2) AS mom_change,
    ROUND(
        100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY order_month)) /
        LAG(total_revenue) OVER (ORDER BY order_month),
        2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY order_month ASC;
