USE customer_churn_db;

-- 1. Total Customers
SELECT COUNT(*) AS total_customers
FROM customers;

-- 2. Churn Rate
SELECT
    COUNT(CASE WHEN is_churned = 1 THEN 1 END) AS churned_customers,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(CASE WHEN is_churned = 1 THEN 1 END) * 100.0 /
        COUNT(*),
        2
    ) AS churn_rate_percent
FROM churn_status;

-- 3. Customers by Subscription Plan
SELECT
    sp.plan_name,
    COUNT(*) AS customer_count
FROM subscriptions s
JOIN subscription_plans sp
    ON s.plan_id = sp.plan_id
GROUP BY sp.plan_name
ORDER BY customer_count DESC;

-- 4. Churn by Plan
SELECT
    sp.plan_name,
    COUNT(*) AS churned_customers
FROM subscriptions s
JOIN subscription_plans sp
    ON s.plan_id = sp.plan_id
JOIN churn_status cs
    ON s.customer_id = cs.customer_id
WHERE cs.is_churned = 1
GROUP BY sp.plan_name
ORDER BY churned_customers DESC;

-- 5. Revenue by Plan
SELECT
    sp.plan_name,
    SUM(p.amount) AS total_revenue
FROM payments p
JOIN subscriptions s
    ON p.subscription_id = s.subscription_id
JOIN subscription_plans sp
    ON s.plan_id = sp.plan_id
WHERE p.payment_status = 'Success'
GROUP BY sp.plan_name
ORDER BY total_revenue DESC;

-- 6. Top 10 Highest Revenue Customers
SELECT *
FROM vw_customer_revenue
ORDER BY total_revenue DESC
LIMIT 10;

-- 7. Customers With Failed Payments
SELECT *
FROM vw_customer_revenue
WHERE failed_payments > 0
ORDER BY failed_payments DESC;

-- 8. High Risk Customers
SELECT *
FROM vw_high_risk_customers
WHERE risk_category = 'High Risk';

-- 9. Most Common Churn Reasons
SELECT
    churn_reason,
    COUNT(*) AS frequency
FROM churn_status
WHERE churn_reason IS NOT NULL
GROUP BY churn_reason
ORDER BY frequency DESC;

-- 10. Average Usage Hours of Churned Customers
SELECT
    ROUND(AVG(us.avg_usage_hours),2) AS avg_usage_hours
FROM vw_usage_summary us
JOIN churn_status cs
    ON us.customer_id = cs.customer_id
WHERE cs.is_churned = 1;