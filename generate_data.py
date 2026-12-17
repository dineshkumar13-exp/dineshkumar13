"""Generate 1,000+ orders with messy CSV staging + cleaning into shoplens.db."""

import csv
import pathlib
import random
import sqlite3
from datetime import datetime, timedelta

BASE_DIR = pathlib.Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "shoplens.db"
CSV_PATH = BASE_DIR / "raw_orders_staging.csv"

random.seed(42)


def build_schema(conn: sqlite3.Connection) -> None:
    """Create normalized 4-table Week 2/3 schema matching existing table/column names."""
    conn.executescript(
        """
        PRAGMA foreign_keys = ON;

        DROP VIEW IF EXISTS monthly_revenue;
        DROP VIEW IF EXISTS customer_summary;
        DROP TABLE IF EXISTS STAGING_ORDERS;
        DROP TABLE IF EXISTS ORDER_ITEMS;
        DROP TABLE IF EXISTS ORDER_ITEM;
        DROP TABLE IF EXISTS ORDERS;
        DROP TABLE IF EXISTS PRODUCTS;
        DROP TABLE IF EXISTS CUSTOMERS;

        CREATE TABLE CUSTOMERS (
            Customer_Id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name VARCHAR(100) NOT NULL,
            customer_email VARCHAR(100) UNIQUE NOT NULL,
            city VARCHAR(50) NOT NULL,
            customer_phone VARCHAR(15),
            customer_address VARCHAR(255),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );

        CREATE TABLE PRODUCTS (
            Product_Id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_category VARCHAR(50) NOT NULL,
            product_name VARCHAR(100) NOT NULL,
            product_description VARCHAR(255),
            product_price DECIMAL(10, 2) NOT NULL CHECK (product_price >= 0),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );

        CREATE TABLE ORDERS (
            Order_Id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            customer_id INTEGER NOT NULL,
            FOREIGN KEY (customer_id) REFERENCES CUSTOMERS(Customer_Id)
        );

        CREATE TABLE ORDER_ITEM (
            Order_Item_Id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER NOT NULL,
            product_id INTEGER NOT NULL,
            quantity INTEGER NOT NULL CHECK (quantity > 0),
            Unit_price DECIMAL(10, 2) NOT NULL CHECK (Unit_price >= 0),
            FOREIGN KEY (order_id) REFERENCES ORDERS(Order_Id),
            FOREIGN KEY (product_id) REFERENCES PRODUCTS(Product_Id)
        );

        CREATE TABLE STAGING_ORDERS (
            raw_order_id TEXT,
            raw_customer_id TEXT,
            raw_order_date TEXT,
            raw_product_id TEXT,
            raw_quantity TEXT,
            raw_unit_price TEXT
        );
        """
    )


def seed_customers_and_products(conn: sqlite3.Connection) -> list[tuple[int, float]]:
    """Insert 60 customers and 15 products (last 2 products intentionally unordered)."""
    cities = [
        "Bengaluru", "Mumbai", "Chennai", "New Delhi", "Hyderabad",
        "Pune", "Kolkata", "Jaipur", "Nagpur", "Gujarat",
    ]
    customers = [
        (
            f"Customer_{i}",
            f"customer{i}@shoplens.com",
            random.choice(cities),
            f"98{random.randint(10000000, 99999999)}",
            f"{random.randint(10, 999)} Market St",
        )
        for i in range(1, 61)
    ]
    conn.executemany(
        "INSERT INTO CUSTOMERS (customer_name, customer_email, city, customer_phone, customer_address) VALUES (?, ?, ?, ?, ?)",
        customers,
    )

    products = [
        ("Electronics", "Smartphone", "Latest model smartphone", 699.99),
        ("Electronics", "Laptop", "High-performance laptop", 1299.99),
        ("Electronics", "Wireless Earbuds", "Noise-cancelling earbuds", 149.99),
        ("Electronics", "Tablet", "11-inch display tablet", 449.99),
        ("Home Appliances", "Vacuum Cleaner", "Bagless upright vacuum", 199.99),
        ("Home Appliances", "Air Conditioner", "Inverter split AC", 499.99),
        ("Home Appliances", "Microwave Oven", "28L convection microwave", 179.99),
        ("Home Appliances", "Air Purifier", "HEPA air purifier", 229.99),
        ("Fashion", "T-Shirt", "100% cotton crew neck", 19.99),
        ("Fashion", "Jeans", "Slim-fit denim jeans", 49.99),
        ("Fashion", "Jacket", "All-weather windbreaker", 89.99),
        ("Fashion", "Backpack", "Water-resistant daypack", 59.99),
        ("Books", "SQL Mastery", "Practical relational database guide", 34.99),
        ("Electronics", "Smartwatch", "Unordered test product 1", 249.99),
        ("Fashion", "Sneakers", "Unordered test product 2", 79.99),
    ]
    conn.executemany(
        "INSERT INTO PRODUCTS (product_category, product_name, product_description, product_price) VALUES (?, ?, ?, ?)",
        products,
    )
    return conn.execute("SELECT Product_Id, product_price FROM PRODUCTS WHERE Product_Id <= 13").fetchall()


def generate_messy_csv(product_rows: list[tuple[int, float]], num_orders: int = 1200) -> None:
    """Create a CSV with 1,200 valid orders plus intentional dirty rows for staging cleanup."""
    start_dt = datetime(2026, 1, 1)
    rows: list[list[str]] = []

    for oid in range(1, num_orders + 1):
        cid = random.randint(1, 60)
        dt = start_dt + timedelta(days=random.randint(0, 345), hours=random.randint(0, 23), minutes=random.randint(0, 59))
        # Mix date formats (YYYY-MM-DD HH:MM:SS and DD/MM/YYYY) to simulate messy CSVs
        date_str = dt.strftime("%d/%m/%Y %H:%M:%S") if oid % 5 == 0 else dt.strftime("%Y-%m-%d %H:%M:%S")
        num_items = random.randint(1, 4)
        chosen_products = random.sample(product_rows, num_items)
        for pid, price in chosen_products:
            qty = random.randint(1, 5)
            rows.append([str(oid), str(cid), date_str, str(pid), str(qty), str(price)])

    # Add intentional dirty rows:
    # 1) Duplicate row (same order_id + product_id)
    rows.append(rows[0][:])
    # 2) Empty customer_id / quantity
    rows.append(["9991", "", "2026-06-15 10:00:00", "1", "2", "699.99"])
    rows.append(["9992", "5", "2026-06-15 10:00:00", "1", "", "699.99"])
    # 3) Invalid quantity (<= 0)
    rows.append(["9993", "5", "2026-06-15 10:00:00", "1", "-2", "699.99"])
    rows.append(["9994", "5", "2026-06-15 10:00:00", "1", "0", "699.99"])
    # 4) Empty date
    rows.append(["9995", "5", "", "1", "1", "699.99"])

    with CSV_PATH.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["raw_order_id", "raw_customer_id", "raw_order_date", "raw_product_id", "raw_quantity", "raw_unit_price"])
        writer.writerows(rows)


def normalize_date(raw_date: str) -> str | None:
    """Convert mixed date formats to ISO YYYY-MM-DD HH:MM:SS."""
    raw_date = (raw_date or "").strip()
    if not raw_date:
        return None
    for fmt in ("%Y-%m-%d %H:%M:%S", "%d/%m/%Y %H:%M:%S", "%Y-%m-%d", "%d/%m/%Y"):
        try:
            return datetime.strptime(raw_date, fmt).strftime("%Y-%m-%d %H:%M:%S")
        except ValueError:
            continue
    return None


def load_and_clean_staging(conn: sqlite3.Connection) -> dict[str, int]:
    """Load CSV into STAGING_ORDERS, clean dirty records, and populate ORDERS + ORDER_ITEM."""
    with CSV_PATH.open("r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        conn.executemany(
            "INSERT INTO STAGING_ORDERS VALUES (:raw_order_id, :raw_customer_id, :raw_order_date, :raw_product_id, :raw_quantity, :raw_unit_price)",
            reader,
        )

    raw_rows = conn.execute("SELECT * FROM STAGING_ORDERS").fetchall()
    seen_items: set[tuple[int, int]] = set()
    orders_map: dict[int, tuple[int, str]] = {}
    clean_items: list[tuple[int, int, int, float]] = []
    stats = {"total_raw": len(raw_rows), "dropped_empty_or_invalid": 0, "dropped_duplicates": 0}

    for raw_oid, raw_cid, raw_dt, raw_pid, raw_qty, raw_price in raw_rows:
        norm_dt = normalize_date(raw_dt)
        if not (raw_oid and raw_cid and norm_dt and raw_pid and raw_qty and raw_price):
            stats["dropped_empty_or_invalid"] += 1
            continue
        try:
            oid = int(raw_oid)
            cid = int(raw_cid)
            pid = int(raw_pid)
            qty = int(raw_qty)
            price = float(raw_price)
        except ValueError:
            stats["dropped_empty_or_invalid"] += 1
            continue

        if qty <= 0 or price < 0:
            stats["dropped_empty_or_invalid"] += 1
            continue

        key = (oid, pid)
        if key in seen_items:
            stats["dropped_duplicates"] += 1
            continue
        seen_items.add(key)

        orders_map[oid] = (cid, norm_dt)
        clean_items.append((oid, pid, qty, price))

    conn.executemany(
        "INSERT INTO ORDERS (Order_Id, customer_id, order_date) VALUES (?, ?, ?)",
        [(oid, cid, dt) for oid, (cid, dt) in sorted(orders_map.items())],
    )
    conn.executemany(
        "INSERT INTO ORDER_ITEM (order_id, product_id, quantity, Unit_price) VALUES (?, ?, ?, ?)",
        clean_items,
    )
    stats["clean_orders"] = len(orders_map)
    stats["clean_items"] = len(clean_items)
    return stats


def main() -> None:
    conn = sqlite3.connect(DB_PATH)
    try:
        build_schema(conn)
        product_rows = seed_customers_and_products(conn)
        generate_messy_csv(product_rows, num_orders=1200)
        stats = load_and_clean_staging(conn)
        conn.commit()
        print("Database populated:", stats)
    finally:
        conn.close()


if __name__ == "__main__":
    main()
