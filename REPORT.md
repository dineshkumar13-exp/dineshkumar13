# ShopLens Executive Business Report (Week 4)

An executive summary answering **10 store-owner business questions** using `shoplens.db` (1,200 orders, 2,949 order items, 60 customers, 15 products).

---

## Entity Relationship Diagram

![ShopLens ER Diagram](er_diagram.png)

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEM : contains
    PRODUCTS ||--o{ ORDER_ITEM : "included in"

    CUSTOMERS {
        int Customer_Id PK
        varchar customer_name
        varchar customer_email UK
        varchar city
        varchar customer_phone
        varchar customer_address
        timestamp created_at
    }
    ORDERS {
        int Order_Id PK
        timestamp order_date
        int customer_id FK
    }
    ORDER_ITEM {
        int Order_Item_Id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal Unit_price
    }
    PRODUCTS {
        int Product_Id PK
        varchar product_category
        varchar product_name
        varchar product_description
        decimal product_price
        timestamp created_at
    }
```

---

## Business Questions, Queries, Results & Recommendations

### Q1. What are the top 5 products by total revenue?
```sql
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
```

| Product_Id | product_name | product_category | units_sold | total_revenue |
|---:|---|---|---:|---:|
| 2 | Laptop | Electronics | 730 | 948,992.70 |
| 1 | Smartphone | Electronics | 648 | 453,593.52 |
| 6 | Air Conditioner | Home Appliances | 702 | 350,992.98 |
| 4 | Tablet | Electronics | 665 | 299,243.35 |
| 8 | Air Purifier | Home Appliances | 700 | 160,993.00 |

**Recommendation:** Prioritize inventory buffer and bundle promotions around **Laptops** and **Smartphones**, which together generate over **\$1.40M** (more than half of total store revenue).

---

### Q2. Which month had the highest revenue and order volume?
*(Reuses Week 3 view `monthly_revenue`)*
```sql
SELECT
    order_month,
    total_orders,
    total_units_sold,
    total_revenue
FROM monthly_revenue
ORDER BY total_revenue DESC
LIMIT 3;
```

| order_month | total_orders | total_units_sold | total_revenue |
|---|---:|---:|---:|
| 2026-07 | 114 | 861 | 293,246.39 |
| 2026-03 | 108 | 833 | 270,696.67 |
| 2026-06 | 117 | 865 | 261,981.35 |

**Recommendation:** Pre-stock high-ticket Electronics before **June–July** and **March**, our two peak revenue windows.

---

### Q3. What is our repeat-customer rate (customers with 2+ orders)?
*(Reuses Week 3 view `customer_summary`)*
```sql
SELECT
    COUNT(*) AS active_customers,
    SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_customer_rate_pct
FROM customer_summary;
```

| active_customers | repeat_customers | repeat_customer_rate_pct |
|---:|---:|---:|
| 60 | 60 | 100.00% |

**Recommendation:** Existing customers are highly loyal (100% repeat rate), so shift marketing budget toward **new customer acquisition** and referral rewards.

---

### Q4. How much revenue and share (%) does each product category generate?
```sql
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
```

| product_category | orders_with_category | units_sold | category_revenue | revenue_share_pct |
|---|---:|---:|---:|---:|
| Electronics | 688 | 2,732 | 1,805,172.68 | 65.77% |
| Home Appliances | 693 | 2,717 | 761,772.83 | 27.76% |
| Fashion | 694 | 2,722 | 151,112.78 | 5.51% |
| Books | 253 | 759 | 26,557.41 | 0.97% |

**Recommendation:** **Electronics** (65.77%) and **Home Appliances** (27.76%) drive **93.53%** of revenue—cross-sell high-margin **Fashion** and **Books** add-ons at checkout to lift basket size.

---

### Q5. Which top 5 cities generate the most revenue and highest AOV?
*(Reuses Week 3 view `customer_summary`)*
```sql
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
```

| city | customers_count | total_orders | total_revenue | avg_order_value |
|---|---:|---:|---:|---:|
| Nagpur | 11 | 244 | 537,672.11 | 2,203.57 |
| Pune | 7 | 149 | 336,693.91 | 2,259.69 |
| Bengaluru | 6 | 129 | 331,390.48 | 2,568.92 |
| Chennai | 7 | 128 | 319,884.99 | 2,499.10 |
| Gujarat | 6 | 121 | 305,640.47 | 2,525.95 |

**Recommendation:** Keep regional fulfillment fastest in **Nagpur** (highest volume) while running premium upsell campaigns in **Bengaluru** (highest AOV at **\$2,568.92**).

---

### Q6. What are our overall Average Order Value (AOV) and average items per order?
```sql
SELECT
    COUNT(DISTINCT o.Order_Id) AS total_orders,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS total_revenue,
    ROUND(1.0 * SUM(oi.quantity) / COUNT(DISTINCT o.Order_Id), 2) AS avg_units_per_order,
    ROUND(SUM(oi.quantity * oi.Unit_price) / COUNT(DISTINCT o.Order_Id), 2) AS avg_order_value
FROM ORDERS o
INNER JOIN ORDER_ITEM oi ON o.Order_Id = oi.order_id;
```

| total_orders | total_units_sold | total_revenue | avg_units_per_order | avg_order_value |
|---:|---:|---:|---:|---:|
| 1,200 | 8,930 | 2,744,615.70 | 7.44 | 2,287.18 |

**Recommendation:** Introduce a **free-shipping or bonus-gift threshold at \$2,500** (just above the current **\$2,287.18** AOV) to nudge multi-item orders higher.

---

### Q7. Who are our top 5 highest-spending VIP customers?
*(Reuses Week 3 view `customer_summary`)*
```sql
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
```

| Customer_Id | customer_name | city | total_orders | total_spend | avg_order_value |
|---:|---|---|---:|---:|---:|
| 11 | Customer_11 | Bengaluru | 33 | 92,722.58 | 2,809.78 |
| 50 | Customer_50 | Nagpur | 30 | 75,942.84 | 2,531.43 |
| 44 | Customer_44 | Bengaluru | 22 | 70,723.37 | 3,214.70 |
| 52 | Customer_52 | Kolkata | 23 | 65,983.26 | 2,868.84 |
| 28 | Customer_28 | Gujarat | 19 | 64,993.27 | 3,420.70 |

**Recommendation:** Enroll these top 5 VIPs into an **early-access / dedicated account tier** to protect their \$65K–\$93K annual spend.

---

### Q8. Which products have never been ordered (dead-stock candidates)?
```sql
SELECT
    p.Product_Id,
    p.product_name,
    p.product_category,
    p.product_price
FROM PRODUCTS p
LEFT JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
WHERE oi.Order_Item_Id IS NULL;
```

| Product_Id | product_name | product_category | product_price |
|---:|---|---|---:|
| 14 | Smartwatch | Electronics | 249.99 |
| 15 | Sneakers | Fashion | 79.99 |

**Recommendation:** Feature **Smartwatch** and **Sneakers** in a clearance/introductory promo or bundle them with **Smartphone** / **Jeans** to trigger first sales.

---

### Q9. Which day of the week brings in the most orders and revenue?
```sql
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
```

| day_of_week | total_orders | total_revenue |
|---|---:|---:|
| Thursday | 175 | 445,796.60 |
| Friday | 176 | 422,736.74 |
| Wednesday | 179 | 402,212.00 |
| Saturday | 177 | 389,591.52 |
| Monday | 161 | 366,033.51 |
| Tuesday | 169 | 365,832.51 |
| Sunday | 163 | 352,412.82 |

**Recommendation:** Schedule email campaigns and flash deals for **Thursday–Friday** (peak revenue days) and test **Sunday** promos to lift weekend traffic.

---

### Q10 (Stretch Goal). Month-over-month revenue growth (%) using `LAG()`
```sql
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
```

| order_month | total_revenue | prev_month_revenue | mom_change | mom_growth_pct |
|---|---:|---:|---:|---:|
| 2026-01 | 193,593.39 | *NULL* | *NULL* | *NULL* |
| 2026-02 | 199,293.43 | 193,593.39 | +5,700.04 | +2.94% |
| 2026-03 | 270,696.67 | 199,293.43 | +71,403.24 | +35.83% |
| 2026-04 | 226,602.65 | 270,696.67 | -44,094.02 | -16.29% |
| 2026-05 | 228,627.16 | 226,602.65 | +2,024.51 | +0.89% |
| 2026-06 | 261,981.35 | 228,627.16 | +33,354.19 | +14.59% |
| 2026-07 | 293,246.39 | 261,981.35 | +31,265.04 | +11.93% |
| 2026-08 | 255,291.64 | 293,246.39 | -37,954.75 | -12.94% |
| 2026-09 | 225,416.72 | 255,291.64 | -29,874.92 | -11.70% |
| 2026-10 | 212,462.71 | 225,416.72 | -12,954.01 | -5.75% |
| 2026-11 | 240,407.37 | 212,462.71 | +27,944.66 | +13.15% |
| 2026-12 | 136,996.22 | 240,407.37 | -103,411.15 | -43.01% |

**Recommendation:** Investigate the **April (-16.29%)** and **August–October** post-peak dips and launch targeted retention campaigns right after **March** and **July** peaks *(note: December 2026 is a partial month up to Dec 12)*.
