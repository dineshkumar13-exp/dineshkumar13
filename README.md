# ShopLens SQL Database

A normalized SQLite e-commerce database (`shoplens.db`) built across Week 1 and Week 2, demonstrating relational schema design, foreign key constraints, and analytical SQL queries.

## Project Structure

- `SCHEMA.sql` — Table definitions, primary/foreign keys, `NOT NULL`, and `CHECK` constraints
- `seeds.sql` — Sample data for customers, products, orders, and multi-item order line items
- `queries.sql` — All Week 1 and Week 2 analytical queries
- `shoplens.db` — SQLite database file

## Database Schema (4 Tables)

1. **`CUSTOMERS`** — Customer profile and location (`Customer_Id`, `customer_name`, `customer_email`, `city`, `customer_phone`, `customer_address`, `created_at`)
2. **`PRODUCTS`** — Product catalog and pricing (`Product_Id`, `product_category`, `product_name`, `product_description`, `product_price`, `created_at`)
3. **`ORDERS`** — Order headers (`Order_Id`, `order_date`, `customer_id`)
4. **`ORDER_ITEM`** — Line items linking orders to products (`Order_Item_Id`, `order_id`, `product_id`, `quantity`, `Unit_price`)

### Key Constraints
- `PRAGMA foreign_keys = ON;` enforced for referential integrity
- `FOREIGN KEY` relationships:
  - `ORDERS.customer_id` → `CUSTOMERS.Customer_Id`
  - `ORDER_ITEM.order_id` → `ORDERS.Order_Id`
  - `ORDER_ITEM.product_id` → `PRODUCTS.Product_Id`
- `NOT NULL` on required fields and `CHECK (quantity > 0)` on `ORDER_ITEM`

## How to Run

1. Run via SQLite CLI:
   ```bash
   sqlite3 shoplens.db < SCHEMA.sql
   sqlite3 shoplens.db < seeds.sql
   sqlite3 shoplens.db < queries.sql
   ```
2. Or in VS Code (SQLite extension): run `SCHEMA.sql`, then `seeds.sql`, then `queries.sql`.

## Queries Included

### Week 1 — Core SQL & Aggregations
1. **Product Catalog** — List all products with their categories and prices
2. **Top Expensive Products** — Top 5 highest-priced products sorted descending
3. **Order Line Totals** — Line items with calculated `Unit_price * quantity`
4. **Customer Spend Summary** — Total orders and total amount spent per customer
5. **City Filter** — All orders placed by customers in a specific city (e.g., `Bengaluru`)
6. **City & Product Revenue** — Total orders and revenue grouped by city and product
7. **Category Performance** — Units sold, min/max price, and total revenue per category
8. **Best-Selling Products** — Top 5 products by total units sold
9. **Total Income** — Overall store revenue across all order items

 # ShopLens SQL Database

A normalized SQLite e-commerce database (`shoplens.db`) built across Week 1 and Week 2, demonstrating relational schema design, foreign key constraints, and analytical SQL queries.

## Project Structure

- `SCHEMA.sql` — Table definitions, primary/foreign keys, `NOT NULL`, and `CHECK` constraints
- `seeds.sql` — Sample data for customers, products, orders, and multi-item order line items
- `queries.sql` — Analytical queries covering Week 1 fundamentals, Week 2 multi-table `JOIN`s, `GROUP BY`, `HAVING`, `LEFT JOIN`, and the city average order value stretch goal
- `shoplens.db` — SQLite database file

## Database Schema (4 Tables)

1. **`CUSTOMERS`** — Customer profile and location (`Customer_Id`, `customer_name`, `customer_email`, `city`, `customer_phone`, `customer_address`, `created_at`)
2. **`PRODUCTS`** — Product catalog and pricing (`Product_Id`, `product_category`, `product_name`, `product_description`, `product_price`, `created_at`)
3. **`ORDERS`** — Order headers (`Order_Id`, `order_date`, `customer_id`)
4. **`ORDER_ITEM`** — Line items linking orders to products (`Order_Item_Id`, `order_id`, `product_id`, `quantity`, `Unit_price`)

### Key Constraints
- `PRAGMA foreign_keys = ON;` enforced for referential integrity
- `FOREIGN KEY` relationships:
  - `ORDERS.customer_id` → `CUSTOMERS.Customer_Id`
  - `ORDER_ITEM.order_id` → `ORDERS.Order_Id`
  - `ORDER_ITEM.product_id` → `PRODUCTS.Product_Id`
- `NOT NULL` on required fields and `CHECK (quantity > 0)` on `ORDER_ITEM`

 
## Key Queries Included

- **Order Line-Item Breakdown** — 4-table `INNER JOIN` (`ORDERS`, `CUSTOMERS`, `ORDER_ITEM`, `PRODUCTS`)
- **Revenue by Category & Month** — `GROUP BY` `strftime('%Y-%m', order_date)` and `product_category`
- **High-Spending Customers** — `GROUP BY` + `HAVING SUM(...) > 1000`
- **Unordered Products** — `LEFT JOIN ORDER_ITEM` with `WHERE Order_Item_Id IS NULL`
- **Average Order Value by City (Stretch Goal)** — Revenue divided by `COUNT(DISTINCT Order_Id)` sorted highest to lowest
