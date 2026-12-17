# ShopLens SQL Database

A normalized SQLite e-commerce database (`shoplens.db`) built across **Week 1**, **Week 2**, and **Week 3**, demonstrating relational schema design, staging data cleaning, CTEs, subqueries, views, and index optimization with `EXPLAIN QUERY PLAN`.

## Project Structure

- `schema.sql` — Normalized 4-table schema (`CUSTOMERS`, `PRODUCTS`, `ORDERS`, `ORDER_ITEM`) with foreign keys, `NOT NULL`, and `CHECK` constraints
- `seed.sql` — Week 2 seed data
- `queries.sql` — Week 1 & Week 2 analytical queries
- `generate_data.py` — Week 3 script that generates a messy CSV (`raw_orders_staging.csv`), loads it into `STAGING_ORDERS`, cleans it, and populates **1,200 orders** and **2,949 order items**
- `week3_queries.sql` — Week 3 CTEs, subqueries, views (`monthly_revenue`, `customer_summary`), indexes, and `EXPLAIN QUERY PLAN` comparisons
- `shoplens.db` — SQLite database file

## Data Cleaning Decisions (Week 3 Staging Pipeline)

When loading `raw_orders_staging.csv` (2,955 raw rows) via `STAGING_ORDERS` into `ORDERS` and `ORDER_ITEM`:
1. **Mixed Date Formats**: Normalized both `DD/MM/YYYY HH:MM:SS` and `YYYY-MM-DD HH:MM:SS` strings to ISO `YYYY-MM-DD HH:MM:SS` so SQLite `strftime()` and date comparisons work consistently.
2. **Empty / Missing Values**: Dropped rows with missing `raw_customer_id`, `raw_order_date`, or `raw_quantity` (3 rows dropped).
3. **Invalid Quantities**: Rejected rows with `quantity <= 0` (`-2` and `0`, 2 rows dropped) before inserting into `ORDER_ITEM` (`CHECK (quantity > 0)`).
4. **Duplicate Line Items**: Deduplicated repeated `(order_id, product_id)` pairs using a seen-key check (1 duplicate row dropped).
5. **Final Clean Load**: **1,200** `ORDERS` and **2,949** `ORDER_ITEM` rows across 60 `CUSTOMERS` and 15 `PRODUCTS` (including 2 unordered products for `LEFT JOIN` verification).

## Week 3 Queries & Views

- **CTEs**:
  - Customer first order date, last order date, total orders, and total spend (`customer_orders`)
  - **Stretch Goal**: RFM-style customer segmentation (`Champions`, `Loyal Customers`, `At Risk`, `Regular`) using chained CTEs (`rfm_base` -> `rfm_scored`)
- **Subqueries**:
  - Products whose total sales exceed their own category's average
  - Customers whose total spend exceeds the overall average customer spend
- **Views**:
  - `monthly_revenue` — Monthly order count, units sold, and revenue
  - `customer_summary` — Per-customer order dates, order count, total spend, and average order value

## `EXPLAIN QUERY PLAN` Before vs. After Indexing

Target query: filtering `ORDERS` + `ORDER_ITEM` for `customer_id = 15` and `order_date >= '2026-10-01'`.

### Before Indexes
```text
SCAN ORDER_ITEM
SEARCH ORDERS USING INTEGER PRIMARY KEY (rowid=?)
```

### Indexes Added
- `idx_orders_customer_date` on `ORDERS(customer_id, order_date)`
- `idx_orders_date` on `ORDERS(order_date)`
- `idx_order_item_order_id` on `ORDER_ITEM(order_id)`
- `idx_order_item_product` on `ORDER_ITEM(product_id)`

### After Indexes
```text
SEARCH ORDERS USING COVERING INDEX idx_orders_customer_date (customer_id=? AND order_date>?)
SEARCH ORDER_ITEM USING INDEX idx_order_item_order_id (order_id=?)
```

## How to Run

```bash
python generate_data.py
sqlite3 shoplens.db < week3_queries.sql
```
