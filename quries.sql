-- 1. Readable list joining orders, order_items, products, and customers
SELECT
    ORDERS.Order_Id,
    ORDERS.order_date,
    CUSTOMERS.customer_name,
    CUSTOMERS.city,
    PRODUCTS.product_name,
    PRODUCTS.product_category,
    ORDER_ITEM.quantity,
    ORDER_ITEM.unit_price,
    ROUND(ORDER_ITEM.quantity * ORDER_ITEM.unit_price, 2) AS line_total
FROM ORDERS
INNER JOIN CUSTOMERS   ON ORDERS.customer_id = CUSTOMERS.Customer_Id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
INNER JOIN PRODUCTS    ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
ORDER BY ORDERS.order_date DESC, ORDERS.Order_Id, ORDER_ITEM.order_item_id;

-- 2. Total revenue per category and per month with GROUP BY
SELECT
    strftime('%Y-%m', ORDERS.order_date) AS order_month,
    PRODUCTS.product_category,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    SUM(ORDER_ITEM.quantity) AS total_units_sold,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.unit_price), 2) AS total_revenue
FROM ORDERS
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
INNER JOIN PRODUCTS    ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
GROUP BY order_month, PRODUCTS.product_category
ORDER BY order_month ASC, total_revenue DESC;

-- 3. Customers who spent more than a chosen amount (e.g., 1000) using HAVING
SELECT
    CUSTOMERS.Customer_Id,
    CUSTOMERS.customer_name,
    CUSTOMERS.city,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.unit_price), 2) AS total_spent
FROM CUSTOMERS
INNER JOIN ORDERS      ON CUSTOMERS.Customer_Id = ORDERS.customer_id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name, CUSTOMERS.city
HAVING SUM(ORDER_ITEM.quantity * ORDER_ITEM.unit_price) > 1000
ORDER BY total_spent DESC;

-- 4. Products that have never been ordered using LEFT JOIN
SELECT
    PRODUCTS.Product_Id,
    PRODUCTS.product_name,
    PRODUCTS.product_category,
    PRODUCTS.product_price
FROM PRODUCTS
LEFT JOIN ORDER_ITEM ON PRODUCTS.Product_Id = ORDER_ITEM.product_id
WHERE ORDER_ITEM.order_item_id IS NULL;
