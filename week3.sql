-- ============================================================================
-- WEEK 3: CTEs, Subqueries, Views, Indexes & EXPLAIN QUERY PLAN
-- ============================================================================

-- 1. CTE: Each customer's first order date and total spend
WITH customer_orders AS (
    SELECT
        CUSTOMERS.Customer_Id,
        CUSTOMERS.customer_name,
        CUSTOMERS.city,
        MIN(ORDERS.order_date) AS first_order_date,
        MAX(ORDERS.order_date) AS last_order_date,
        COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
        ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS total_spend
    FROM CUSTOMERS
    INNER JOIN ORDERS     ON CUSTOMERS.Customer_Id = ORDERS.customer_id
    INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
    GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name, CUSTOMERS.city
)
SELECT
    Customer_Id,
    customer_name,
    city,
    first_order_date,
    last_order_date,
    total_orders,
    total_spend
FROM customer_orders
ORDER BY total_spend DESC;

-- 2. CTE (Stretch Goal): RFM-style Customer Segmentation (Recency, Frequency, Monetary)
WITH rfm_base AS (
    SELECT
        CUSTOMERS.Customer_Id,
        CUSTOMERS.customer_name,
        CAST(julianday('2026-12-31') - julianday(MAX(ORDERS.order_date)) AS INTEGER) AS recency_days,
        COUNT(DISTINCT ORDERS.Order_Id) AS frequency,
        ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS monetary
    FROM CUSTOMERS
    INNER JOIN ORDERS     ON CUSTOMERS.Customer_Id = ORDERS.customer_id
    INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
    GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name
),
rfm_scored AS (
    SELECT
        Customer_Id,
        customer_name,
        recency_days,
        frequency,
        monetary,
        CASE
            WHEN recency_days <= 30 AND frequency >= 20 AND monetary >= 10000 THEN 'Champions'
            WHEN recency_days <= 60 AND frequency >= 15 THEN 'Loyal Customers'
            WHEN recency_days > 90 THEN 'At Risk'
            ELSE 'Regular'
        END AS segment
    FROM rfm_base
)
SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency), 1) AS avg_frequency,
    ROUND(AVG(monetary), 2) AS avg_monetary
FROM rfm_scored
GROUP BY segment
ORDER BY avg_monetary DESC;

-- 3. SUBQUERY: Products whose total sales are above their category average
SELECT
    p.Product_Id,
    p.product_name,
    p.product_category,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS product_sales
FROM PRODUCTS p
INNER JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
GROUP BY p.Product_Id, p.product_name, p.product_category
HAVING SUM(oi.quantity * oi.Unit_price) > (
    SELECT AVG(cat_totals.total_sales)
    FROM (
        SELECT
            p2.Product_Id,
            SUM(oi2.quantity * oi2.Unit_price) AS total_sales
        FROM PRODUCTS p2
        INNER JOIN ORDER_ITEM oi2 ON p2.Product_Id = oi2.product_id
        WHERE p2.product_category = p.product_category
        GROUP BY p2.Product_Id
    ) AS cat_totals
)
ORDER BY p.product_category, product_sales DESC;

-- 4. SUBQUERY: Customers who spent more than the overall average customer spend
SELECT
    c.Customer_Id,
    c.customer_name,
    c.city,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS total_spend
FROM CUSTOMERS c
INNER JOIN ORDERS o     ON c.Customer_Id = o.customer_id
INNER JOIN ORDER_ITEM oi ON o.Order_Id = oi.order_id
GROUP BY c.Customer_Id, c.customer_name, c.city
HAVING SUM(oi.quantity * oi.Unit_price) > (
    SELECT AVG(cust_spend.total_spend)
    FROM (
        SELECT SUM(oi2.quantity * oi2.Unit_price) AS total_spend
        FROM ORDERS o2
        INNER JOIN ORDER_ITEM oi2 ON o2.Order_Id = oi2.order_id
        GROUP BY o2.customer_id
    ) AS cust_spend
)
ORDER BY total_spend DESC;

-- 5. VIEWS: monthly_revenue and customer_summary
DROP VIEW IF EXISTS monthly_revenue;
CREATE VIEW monthly_revenue AS
SELECT
    strftime('%Y-%m', ORDERS.order_date) AS order_month,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    SUM(ORDER_ITEM.quantity) AS total_units_sold,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS total_revenue
FROM ORDERS
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
GROUP BY order_month
ORDER BY order_month ASC;

DROP VIEW IF EXISTS customer_summary;
CREATE VIEW customer_summary AS
SELECT
    CUSTOMERS.Customer_Id,
    CUSTOMERS.customer_name,
    CUSTOMERS.city,
    MIN(ORDERS.order_date) AS first_order_date,
    MAX(ORDERS.order_date) AS last_order_date,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS total_spend,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price) / COUNT(DISTINCT ORDERS.Order_Id), 2) AS avg_order_value
FROM CUSTOMERS
INNER JOIN ORDERS     ON CUSTOMERS.Customer_Id = ORDERS.customer_id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name, CUSTOMERS.city;

SELECT * FROM monthly_revenue;
SELECT * FROM customer_summary ORDER BY total_spend DESC LIMIT 10;

-- 6. INDEXES & EXPLAIN QUERY PLAN (Run BEFORE and AFTER creating indexes)
-- Slow filter query: orders in Q4 2026 for a specific customer
EXPLAIN QUERY PLAN
SELECT
    ORDERS.Order_Id,
    ORDERS.order_date,
    ORDER_ITEM.product_id,
    ORDER_ITEM.quantity,
    ORDER_ITEM.Unit_price
FROM ORDERS
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
WHERE ORDERS.customer_id = 15
  AND ORDERS.order_date >= '2026-10-01';

CREATE INDEX IF NOT EXISTS idx_orders_customer_date ON ORDERS(customer_id, order_date);
CREATE INDEX IF NOT EXISTS idx_orders_date          ON ORDERS(order_date);
CREATE INDEX IF NOT EXISTS idx_order_item_order_id  ON ORDER_ITEM(order_id);
CREATE INDEX IF NOT EXISTS idx_order_item_product   ON ORDER_ITEM(product_id);

EXPLAIN QUERY PLAN
SELECT
    ORDERS.Order_Id,
    ORDERS.order_date,
    ORDER_ITEM.product_id,
    ORDER_ITEM.quantity,
    ORDER_ITEM.Unit_price
FROM ORDERS
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
WHERE ORDERS.customer_id = 15
  AND ORDERS.order_date >= '2026-10-01';
