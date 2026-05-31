import streamlit as st
import pandas as pd
import plotly.express as px
from sqlalchemy import create_engine

# -----------------------------
# Database connection
# -----------------------------

DB_USER = "root"
DB_PASSWORD = "YOUR_PASSWORD"
DB_HOST = "localhost"
DB_PORT = "3306"
DB_NAME = "customer_churn_db"

engine = create_engine(
    f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

# -----------------------------
# Page settings
# -----------------------------

st.set_page_config(
    page_title="Customer Churn Dashboard",
    layout="wide"
)

st.title("Customer Churn SQL Analysis Dashboard")
st.write("An advanced SQL-based dashboard for analyzing customer churn, revenue, usage, and risk.")

# -----------------------------
# Helper function
# -----------------------------

def load_data(query):
    return pd.read_sql(query, engine)

# -----------------------------
# KPI Queries
# -----------------------------

total_customers = load_data("SELECT COUNT(*) AS value FROM customers")["value"][0]

churned_customers = load_data("""
    SELECT COUNT(*) AS value 
    FROM churn_status 
    WHERE is_churned = 1
""")["value"][0]

total_revenue = load_data("""
    SELECT COALESCE(SUM(amount), 0) AS value
    FROM payments
    WHERE payment_status = 'Success'
""")["value"][0]

high_risk_customers = load_data("""
    SELECT COUNT(*) AS value
    FROM vw_high_risk_customers
    WHERE risk_category = 'High Risk'
""")["value"][0]

churn_rate = round((churned_customers / total_customers) * 100, 2)

# -----------------------------
# KPI Cards
# -----------------------------

col1, col2, col3, col4 = st.columns(4)

col1.metric("Total Customers", total_customers)
col2.metric("Churned Customers", churned_customers)
col3.metric("Churn Rate", f"{churn_rate}%")
col4.metric("High Risk Customers", high_risk_customers)

st.metric("Total Successful Revenue", f"₹{total_revenue:,.2f}")

st.divider()

# -----------------------------
# Charts
# -----------------------------

col1, col2 = st.columns(2)

with col1:
    st.subheader("Churn by Subscription Plan")

    churn_by_plan = load_data("""
        SELECT
            plan_name,
            COUNT(*) AS churned_customers
        FROM vw_customer_profile
        WHERE is_churned = 1
        GROUP BY plan_name
        ORDER BY churned_customers DESC
    """)

    fig = px.bar(
        churn_by_plan,
        x="plan_name",
        y="churned_customers",
        title="Churned Customers by Plan"
    )

    st.plotly_chart(fig, use_container_width=True)

with col2:
    st.subheader("Revenue by Plan")

    revenue_by_plan = load_data("""
        SELECT
            cp.plan_name,
            SUM(cr.total_revenue) AS revenue
        FROM vw_customer_profile cp
        JOIN vw_customer_revenue cr
            ON cp.customer_id = cr.customer_id
        GROUP BY cp.plan_name
        ORDER BY revenue DESC
    """)

    fig = px.pie(
        revenue_by_plan,
        names="plan_name",
        values="revenue",
        title="Revenue Share by Plan"
    )

    st.plotly_chart(fig, use_container_width=True)

# -----------------------------
# Monthly Revenue Trend
# -----------------------------

st.subheader("Monthly Revenue Trend")

monthly_revenue = load_data("""
    SELECT
        DATE_FORMAT(payment_date, '%%Y-%%m') AS month,
        SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'Success'
    GROUP BY month
    ORDER BY month
""")

fig = px.line(
    monthly_revenue,
    x="month",
    y="revenue",
    markers=True,
    title="Monthly Revenue Trend"
)

st.plotly_chart(fig, use_container_width=True)

# -----------------------------
# Churn Reasons
# -----------------------------

st.subheader("Most Common Churn Reasons")

churn_reasons = load_data("""
    SELECT
        churn_reason,
        COUNT(*) AS frequency
    FROM churn_status
    WHERE churn_reason IS NOT NULL
    GROUP BY churn_reason
    ORDER BY frequency DESC
""")

fig = px.bar(
    churn_reasons,
    x="churn_reason",
    y="frequency",
    title="Churn Reason Distribution"
)

st.plotly_chart(fig, use_container_width=True)

# -----------------------------
# High Risk Customers Table
# -----------------------------

st.subheader("High Risk Customers")

high_risk_df = load_data("""
    SELECT
        customer_id,
        customer_name,
        city,
        plan_name,
        total_logins,
        avg_usage_hours,
        failed_payments,
        total_tickets,
        avg_satisfaction_score,
        risk_category
    FROM vw_high_risk_customers
    WHERE risk_category = 'High Risk'
    ORDER BY failed_payments DESC, total_tickets DESC
""")

st.dataframe(high_risk_df, use_container_width=True)

# -----------------------------
# Top Revenue Customers
# -----------------------------

st.subheader("Top 10 Revenue Customers")

top_customers = load_data("""
    SELECT
        customer_id,
        customer_name,
        total_payments,
        total_revenue,
        failed_payments
    FROM vw_customer_revenue
    ORDER BY total_revenue DESC
    LIMIT 10
""")

st.dataframe(top_customers, use_container_width=True)