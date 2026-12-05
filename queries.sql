--1. LIST OF PRODUCTS WITH THEIR CATEGORIES AND PRICES
SELECT product_name, product_category, product_price FROM PRODUCTS;
--2. Top 3 most expensive products
SELECT product_name, product_price FROM PRODUCTS
ORDER BY product_price DESC LIMIT 5;

-- 3. Order line items with calculated line_total
SELECT
    ORDERS.Order_Id,
    CUSTOMERS.customer_name,
    PRODUCTS.product_name,
    PRODUCTS.product_price,
    ORDERS.quantity,
    PRODUCTS.product_price * ORDERS.quantity AS line_total
FROM ORDERS
JOIN CUSTOMERS ON ORDERS.customer_id = CUSTOMERS.Customer_Id
JOIN PRODUCTS  ON ORDERS.product_id  = PRODUCTS.Product_Id
ORDER BY line_total DESC;


-- 4. Total orders and total amount spent by each customer
SELECT
    CUSTOMERS.customer_name,
    COUNT(ORDERS.Order_Id) AS total_orders,
    SUM(PRODUCTS.product_price * ORDERS.quantity) AS total_spent
FROM ORDERS
JOIN CUSTOMERS ON ORDERS.customer_id = CUSTOMERS.Customer_Id
JOIN PRODUCTS  ON ORDERS.product_id  = PRODUCTS.Product_Id
GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name
ORDER BY total_spent DESC;

-- 5. All orders placed by customers from one specific city (e.g., 'Bengaluru')
SELECT
    ORDERS.Order_Id,
    CUSTOMERS.customer_name,
    CUSTOMERS.city,
    PRODUCTS.product_name,
    ORDERS.quantity,
    ORDERS.order_date
FROM ORDERS
JOIN CUSTOMERS ON ORDERS.customer_id = CUSTOMERS.Customer_Id
JOIN PRODUCTS  ON ORDERS.product_id  = PRODUCTS.Product_Id
WHERE CUSTOMERS.city = 'Bengaluru';

-- 6. Total orders from each city with product_name  and revenue by city
SELECT

    CUSTOMERS.city ,
    PRODUCTS.product_name,
    COUNT(ORDERS.Order_Id) AS total_orders,
    SUM(PRODUCTS.product_price * ORDERS.quantity) AS total_revenue
FROM ORDERS
JOIN CUSTOMERS ON ORDERS.customer_id = CUSTOMERS.Customer_Id   
JOIN PRODUCTS ON ORDERS.product_id = PRODUCTS.Product_Id
GROUP BY CUSTOMERS.city, PRODUCTS.product_name
ORDER BY total_revenue DESC;



-- 7. Total units sold  with the price of products in the category and revenue per product category
SELECT
    PRODUCTS.product_category,
    SUM(ORDERS.quantity) AS total_quantity,
    MIN(PRODUCTS.product_price) AS min_price,
    MAX(PRODUCTS.product_price) AS max_price,
    SUM(PRODUCTS.product_price * ORDERS.quantity) AS total_revenue
FROM ORDERS
JOIN PRODUCTS ON ORDERS.product_id = PRODUCTS.Product_Id
GROUP BY PRODUCTS.product_category  
ORDER BY total_revenue DESC;
-- 8. Top 5 best-selling products
SELECT
    PRODUCTS.product_name,
    SUM(ORDERS.quantity) AS total_units_sold,
    SUM(PRODUCTS.product_price * ORDERS.quantity) AS total_revenue
    FROM ORDERS
JOIN PRODUCTS ON ORDERS.product_id = PRODUCTS.Product_Id
GROUP BY PRODUCTS.product_name
ORDER BY total_units_sold DESC
LIMIT 5;

--9. TOTAL INCOME
SELECT SUM(PRODUCTS.product_price * ORDERS.quantity) AS total_income
FROM ORDERS
JOIN PRODUCTS ON ORDERS.product_id = PRODUCTS.Product_Id;