--1. LIST OF PRODUCTS WITH THEIR CATEGORIES AND PRICES
SELECT product_name, product_category, product_price FROM PRODUCTS;
--2. Top 5 most expensive products
SELECT product_name, product_price FROM PRODUCTS
ORDER BY product_price DESC LIMIT 5;

-- 3. Order line items with calculated line_total
SELECT
    ORDERS.Order_Id,
    CUSTOMERS.customer_name,
    PRODUCTS.product_name,
    ORDER_ITEM.Unit_price,
    ORDER_ITEM.quantity,
    ROUND(ORDER_ITEM.Unit_price * ORDER_ITEM.quantity, 2) AS line_total
FROM ORDERS
INNER JOIN CUSTOMERS  ON ORDERS.customer_id = CUSTOMERS.Customer_Id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
INNER JOIN PRODUCTS   ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
ORDER BY line_total DESC;

-- 4. Total orders and total amount spent by each customer
SELECT
    CUSTOMERS.customer_name,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    ROUND(SUM(ORDER_ITEM.Unit_price * ORDER_ITEM.quantity), 2) AS total_spent
FROM ORDERS
INNER JOIN CUSTOMERS  ON ORDERS.customer_id = CUSTOMERS.Customer_Id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name
ORDER BY total_spent DESC;

-- 5. All orders placed by customers from one specific city (e.g., 'Bengaluru')
SELECT
    ORDERS.Order_Id,
    CUSTOMERS.customer_name,
    CUSTOMERS.city,
    PRODUCTS.product_name,
    ORDER_ITEM.quantity,
    ORDERS.order_date
FROM ORDERS
INNER JOIN CUSTOMERS  ON ORDERS.customer_id = CUSTOMERS.Customer_Id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
INNER JOIN PRODUCTS   ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
WHERE CUSTOMERS.city = 'Bengaluru';

-- 6. Total orders from each city with product_name and revenue by city
SELECT
    CUSTOMERS.city,
    PRODUCTS.product_name,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    ROUND(SUM(ORDER_ITEM.Unit_price * ORDER_ITEM.quantity), 2) AS total_revenue
FROM ORDERS
INNER JOIN CUSTOMERS  ON ORDERS.customer_id = CUSTOMERS.Customer_Id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
INNER JOIN PRODUCTS   ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
GROUP BY CUSTOMERS.city, PRODUCTS.product_name
ORDER BY total_revenue DESC;

-- 7. Total units sold with the price of products in the category and revenue per product category
SELECT
    PRODUCTS.product_category,
    SUM(ORDER_ITEM.quantity) AS total_quantity,
    MIN(PRODUCTS.product_price) AS min_price,
    MAX(PRODUCTS.product_price) AS max_price,
    ROUND(SUM(ORDER_ITEM.Unit_price * ORDER_ITEM.quantity), 2) AS total_revenue
FROM ORDER_ITEM
INNER JOIN PRODUCTS ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
GROUP BY PRODUCTS.product_category
ORDER BY total_revenue DESC;

-- 8. Top 5 best-selling products
SELECT
    PRODUCTS.product_name,
    SUM(ORDER_ITEM.quantity) AS total_units_sold,
    ROUND(SUM(ORDER_ITEM.Unit_price * ORDER_ITEM.quantity), 2) AS total_revenue
FROM ORDER_ITEM
INNER JOIN PRODUCTS ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
GROUP BY PRODUCTS.product_name
ORDER BY total_units_sold DESC
LIMIT 5;

-- 9. TOTAL INCOME
SELECT ROUND(SUM(ORDER_ITEM.Unit_price * ORDER_ITEM.quantity), 2) AS total_income
FROM ORDER_ITEM;



SELECT
    CUSTOMERS.city,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price) / COUNT(DISTINCT ORDERS.Order_Id), 2) AS avg_order_value
FROM CUSTOMERS
INNER JOIN ORDERS     ON CUSTOMERS.Customer_Id = ORDERS.customer_id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
GROUP BY CUSTOMERS.city
ORDER BY avg_order_value DESC;

SELECT
    strftime('%Y-%m', ORDERS.order_date) AS order_month,
    PRODUCTS.product_category,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    SUM(ORDER_ITEM.quantity) AS total_units_sold,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS total_revenue
FROM ORDERS
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
INNER JOIN PRODUCTS   ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
GROUP BY order_month, PRODUCTS.product_category
ORDER BY order_month ASC, total_revenue DESC;



--  Customers who spent more than 1000
SELECT

    CUSTOMERS.Customer_Id,
    CUSTOMERS.customer_name,
    CUSTOMERS.city,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS total_spent
FROM CUSTOMERS
INNER JOIN ORDERS     ON CUSTOMERS.Customer_Id = ORDERS.customer_id
INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id
GROUP BY CUSTOMERS.Customer_Id, CUSTOMERS.customer_name, CUSTOMERS.city
HAVING SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price) > 1000
ORDER BY total_spent DESC;

--  Products that have never been ordered
SELECT

    PRODUCTS.Product_Id,
    PRODUCTS.product_name,
    PRODUCTS.product_category,
    PRODUCTS.product_price
FROM PRODUCTS
LEFT JOIN ORDER_ITEM ON PRODUCTS.Product_Id = ORDER_ITEM.product_id
WHERE ORDER_ITEM.Order_Item_Id IS NULL; 


 SELECT
     strftime('%Y-%m', ORDERS.order_date) AS order_month,
    PRODUCTS.product_category,
    COUNT(DISTINCT ORDERS.Order_Id) AS total_orders,
    SUM(ORDER_ITEM.quantity) AS total_units_sold,
    ROUND(SUM(ORDER_ITEM.quantity * ORDER_ITEM.Unit_price), 2) AS total_revenue 
    
  FROM ORDERS

    INNER JOIN ORDER_ITEM ON ORDERS.Order_Id = ORDER_ITEM.order_id 
    INNER JOIN PRODUCTS ON ORDER_ITEM.product_id = PRODUCTS.Product_Id
GROUP BY order_month, PRODUCTS.product_category;
  

  
