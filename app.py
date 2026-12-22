"""ShopLens 1-Page Executive Dashboard (Optional Week 4 Streamlit App)."""

import pathlib
import sqlite3
import pandas as pd
import streamlit as st

st.set_page_config(page_title="ShopLens Executive Report", layout="wide")
DB_PATH = pathlib.Path(__file__).resolve().parent / "shoplens.db"


@st.cache_data
def query_df(sql: str) -> pd.DataFrame:
    with sqlite3.connect(DB_PATH) as conn:
        return pd.read_sql_query(sql, conn)


st.title("ShopLens Executive Dashboard")
st.caption("Week 4 Business Report backed by SQLite (shoplens.db)")

kpis = query_df(
    """
    SELECT
        COUNT(DISTINCT o.Order_Id) AS total_orders,
        SUM(oi.quantity) AS total_units,
        ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS total_revenue,
        ROUND(SUM(oi.quantity * oi.Unit_price) / COUNT(DISTINCT o.Order_Id), 2) AS aov
    FROM ORDERS o
    INNER JOIN ORDER_ITEM oi ON o.Order_Id = oi.order_id;
    """
).iloc[0]

c1, c2, c3, c4 = st.columns(4)
c1.metric("Total Orders", f"{int(kpis['total_orders']):,}")
c2.metric("Units Sold", f"{int(kpis['total_units']):,}")
c3.metric("Total Revenue", f"${kpis['total_revenue']:,.2f}")
c4.metric("Average Order Value", f"${kpis['aov']:,.2f}")

col_left, col_right = st.columns(2)

with col_left:
    st.subheader("Monthly Revenue Trend")
    monthly_df = query_df("SELECT order_month, total_revenue FROM monthly_revenue ORDER BY order_month;")
    st.line_chart(monthly_df.set_index("order_month"))

with col_right:
    st.subheader("Revenue by Category")
    cat_df = query_df(
        """
        SELECT p.product_category, ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS revenue
        FROM PRODUCTS p
        INNER JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
        GROUP BY p.product_category
        ORDER BY revenue DESC;
        """
    )
    st.bar_chart(cat_df.set_index("product_category"))

col_b1, col_b2 = st.columns(2)

with col_b1:
    st.subheader("Top 5 Products by Revenue")
    prod_df = query_df(
        """
        SELECT p.product_name, ROUND(SUM(oi.quantity * oi.Unit_price), 2) AS revenue
        FROM PRODUCTS p
        INNER JOIN ORDER_ITEM oi ON p.Product_Id = oi.product_id
        GROUP BY p.Product_Id, p.product_name
        ORDER BY revenue DESC
        LIMIT 5;
        """
    )
    st.bar_chart(prod_df.set_index("product_name"))

with col_b2:
    st.subheader("Top 5 Cities by Revenue")
    city_df = query_df(
        """
        SELECT city, ROUND(SUM(total_spend), 2) AS total_revenue
        FROM customer_summary
        GROUP BY city
        ORDER BY total_revenue DESC
        LIMIT 5;
        """
    )
    st.bar_chart(city_df.set_index("city"))
