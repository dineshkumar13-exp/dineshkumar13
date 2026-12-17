PRAGMA foreign_keys = ON;

INSERT INTO CUSTOMERS (customer_name, customer_email, city, customer_phone, customer_address) VALUES
('VIRAT', 'virat@gmail.com', 'Bengaluru', '9864523319', '123 Main St'),
('PHIL', 'phil@gmail.com', 'Uttra Pradesh', '9876543210', '456 Oak Ave'),
('PADIKAL', 'padikal@gmail.com', 'Gujarat', '7343363681', '789 Pine Rd'),
('RAJAT', 'rajat@gmail.com', 'Nagpur', '8976543210', '123 Main St'),
('JITESH', 'jitesh@gmail.com', 'Chennai', '8123456789', '456 Oak Ave'),
('TIM', 'tim@gmail.com', 'New Delhi', '7890123456', '789 Pine Rd'),
('DAVID', 'david@gmail.com', 'Chennai', '9374856120', '123 Main St'),
('ROMARIO', 'romario@gmail.com', 'Mumbai', '6343363681', '456 Oak Ave'),
('KRUNAL', 'krunal@gmail.com', 'Hyderabad', '9283746535', '789 Pine Rd'),
('BHUVI', 'bhavi@gmail.com', 'Pune', '7243363681', '123 Main St'),
('HAZELWOOD', 'hazelwood@gmail.com', 'Bengaluru', '8072521617', '456 Oak Ave'),
('SUYASH', 'suyash@gmail.com', 'Kolkata', '9342892567', '789 Pine Rd'),
('SIRAJ', 'siraj@gmail.com', 'Jaipur', '8987629345', '123 Main St'),
('FAF', 'faf@gmail.com', 'Cape Town', '098-765-4321', '456 Oak Ave'),
('ABD', 'abd@gmail.com', 'Dubai', '555-123-4567', '789 Pine Rd');

INSERT INTO PRODUCTS (product_category, product_name, product_description, product_price) VALUES
('Electronics', 'Smartphone', 'Latest model smartphone with advanced features', 699.99),
('Electronics', 'Laptop', 'High-performance laptop for work and gaming', 1299.99),
('Home Appliances', 'Vacuum Cleaner', 'Powerful vacuum cleaner for home use', 199.99),
('Home Appliances', 'Air Conditioner', 'Energy-efficient air conditioner for cooling', 499.99),
('Fashion', 'T-Shirt', 'Comfortable cotton t-shirt in various colors', 19.99),
('Fashion', 'Jeans', 'Stylish denim jeans for casual wear', 49.99),
('Electronics', 'Smartwatch', 'Fitness and notification smartwatch', 249.99),
('Fashion', 'Sneakers', 'Lightweight running sneakers', 79.99);

INSERT INTO ORDERS (customer_id, order_date) VALUES
(1, '2026-09-05 10:15:00'),
(2, '2026-09-12 14:30:00'),
(3, '2026-09-18 09:45:00'),
(4, '2026-09-25 16:20:00'),
(5, '2026-10-03 11:00:00'),
(6, '2026-10-10 13:10:00'),
(7, '2026-10-17 18:05:00'),
(8, '2026-10-24 12:40:00'),
(9, '2026-11-02 15:25:00'),
(10, '2026-11-09 10:50:00'),
(11, '2026-11-16 17:15:00'),
(12, '2026-11-23 19:30:00'),
(13, '2026-12-01 09:10:00'),
(14, '2026-12-04 14:00:00'),
(15, '2026-12-07 16:45:00'),
(1, '2026-12-08 11:20:00');

-- Most orders contain 1-4 items (Products 7 and 8 are intentionally never ordered)
INSERT INTO ORDER_ITEMS (order_id, product_id, quantity, unit_price) VALUES
-- Order 1 (3 items)
(1, 1, 1, 699.99),
(1, 5, 2, 19.99),
(1, 6, 1, 49.99),
-- Order 2 (2 items)
(2, 2, 1, 1299.99),
(2, 3, 1, 199.99),
-- Order 3 (4 items)
(3, 3, 2, 199.99),
(3, 4, 1, 499.99),
(3, 5, 3, 19.99),
(3, 6, 2, 49.99),
-- Order 4 (1 item)
(4, 4, 1, 499.99),
-- Order 5 (3 items)
(5, 1, 1, 699.99),
(5, 2, 1, 1299.99),
(5, 5, 4, 19.99),
-- Order 6 (2 items)
(6, 5, 2, 19.99),
(6, 6, 2, 49.99),
-- Order 7 (3 items)
(7, 1, 1, 699.99),
(7, 3, 1, 199.99),
(7, 6, 1, 49.99),
-- Order 8 (2 items)
(8, 2, 1, 1299.99),
(8, 4, 1, 499.99),
-- Order 9 (4 items)
(9, 1, 1, 699.99),
(9, 3, 1, 199.99),
(9, 5, 2, 19.99),
(9, 6, 1, 49.99),
-- Order 10 (2 items)
(10, 4, 2, 499.99),
(10, 5, 1, 19.99),
-- Order 11 (3 items)
(11, 2, 1, 1299.99),
(11, 5, 3, 19.99),
(11, 6, 2, 49.99),
-- Order 12 (1 item)
(12, 6, 3, 49.99),
-- Order 13 (2 items)
(13, 1, 2, 699.99),
(13, 3, 1, 199.99),
-- Order 14 (3 items)
(14, 2, 1, 1299.99),
(14, 4, 1, 499.99),
(14, 5, 2, 19.99),
-- Order 15 (2 items)
(15, 3, 2, 199.99),
(15, 6, 2, 49.99),
-- Order 16 (3 items)
(16, 2, 1, 1299.99),
(16, 4, 1, 499.99),
(16, 6, 1, 49.99);
