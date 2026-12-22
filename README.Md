# ShopLens SQL Database

A normalized SQLite e-commerce database (`shoplens.db`) built across **Week 1–4**, demonstrating relational schema design, staging data cleaning, CTEs, subqueries, views, index optimization with `EXPLAIN QUERY PLAN`, and an executive business report.

## Project Structure

- `schema.sql` — Normalized 4-table schema (`CUSTOMERS`, `PRODUCTS`, `ORDERS`, `ORDER_ITEM`) with foreign keys, `NOT NULL`, and `CHECK` constraints
- `seed.sql` — Week 2 seed data
- `queries.sql` — Week 1 & Week 2 analytical queries
- `generate_data.py` — Week 3 script that generates a messy CSV (`raw_orders_staging.csv`), loads it into `STAGING_ORDERS`, cleans it, and populates **1,200 orders** and **2,949 order items**
- `week3_queries.sql` — Week 3 CTEs, subqueries, views (`monthly_revenue`, `customer_summary`), indexes, and `EXPLAIN QUERY PLAN` comparisons
- `report.sql` — Week 4 executive report queries (10 business questions, including `LAG()` MoM growth)
- `REPORT.md` — Executive report with ER diagram, queries, verified results, and one-line recommendations
- `er_diagram.png` — Exported ER diagram matching the final 4-table schema
- `app.py` & `requirements.txt` — Optional 1-page Streamlit dashboard
- `shoplens.db` — SQLite database file

## Data Cleaning Decisions (Week 3 Staging Pipeline)

When loading `raw_orders_staging.csv` (2,955 raw rows) via `STAGING_ORDERS` into `ORDERS` and `ORDER_ITEM`:
1. **Mixed Date Formats**: Normalized both `DD/MM/YYYY HH:MM:SS` and `YYYY-MM-DD HH:MM:SS` strings to ISO `YYYY-MM-DD HH:MM:SS` so SQLite `strftime()` and date comparisons work consistently.
2. **Empty / Missing Values**: Dropped rows with missing `raw_customer_id`, `raw_order_date`, or `raw_quantity` (3 rows dropped).
3. **Invalid Quantities**: Rejected rows with `quantity <= 0` (`-2` and `0`, 2 rows dropped) before inserting into `ORDER_ITEM` (`CHECK (quantity > 0)`).
4. **Duplicate Line Items**: Deduplicated repeated `(order_id, product_id)` pairs using a seen-key check (1 duplicate row dropped).
5. **Final Clean Load**: **1,200** `ORDERS` and **2,949** `ORDER_ITEM` rows across 60 `CUSTOMERS` and 15 `PRODUCTS` (including 2 unordered products for `LEFT JOIN` verification).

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

## Rebuild & Run from Scratch

1. **Generate and clean the database (1,200 orders):**
   ```powershell
   python generate_data.py
   ```
2. **Create Week 3 views & indexes and run Week 3 queries:**
   ```powershell
   python -c "import sqlite3, pathlib; c=sqlite3.connect('shoplens.db'); c.executescript(pathlib.Path('week3_queries.sql').read_text()); c.commit()"
   ```
3. **Run the Week 4 executive report (`report.sql`):**
   - Open `report.sql` in VS Code (with `SQLite: shoplens.db` selected) and click **Run Query**, or run via Python:
   ```powershell
   python -c "import sqlite3, pathlib; c=sqlite3.connect('shoplens.db'); [print(c.execute(s).fetchall()) for s in pathlib.Path('report.sql').read_text().split(';') if s.strip() and not all(l.strip().startswith('--') or not l.strip() for l in s.strip().splitlines())]"
   ```
4. **Optional Streamlit Dashboard:**
   ```powershell
   pip install -r requirements.txt
   streamlit run app.py
   ```
