USE customer_churn_db;

-- 1. Monthly Revenue Trend
SELECT
    DATE_FORMAT(payment_date, '%Y-%m') AS month,
    SUM(amount) AS revenue
FROM payments
WHERE payment_status = 'Success'
GROUP BY month
ORDER BY month;

-- 2. Churn Rate By Plan
SELECT
    sp.plan_name,
    ROUND(
        SUM(CASE WHEN cs.is_churned = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM subscriptions s
JOIN subscription_plans sp
    ON s.plan_id = sp.plan_id
JOIN churn_status cs
    ON s.customer_id = cs.customer_id
GROUP BY sp.plan_name
ORDER BY churn_rate DESC;

-- 3. Top Cities By Churn
SELECT
    c.city,
    COUNT(*) AS churn_count
FROM customers c
JOIN churn_status cs
    ON c.customer_id = cs.customer_id
WHERE cs.is_churned = 1
GROUP BY c.city
ORDER BY churn_count DESC
LIMIT 10;

-- 4. Customer Lifetime Revenue
SELECT
    c.customer_id,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    SUM(p.amount) AS lifetime_revenue
FROM customers c
JOIN subscriptions s
    ON c.customer_id = s.customer_id
JOIN payments p
    ON s.subscription_id = p.subscription_id
WHERE p.payment_status = 'Success'
GROUP BY c.customer_id, customer_name
ORDER BY lifetime_revenue DESC
LIMIT 20;

-- 5. Support Tickets vs Churn
SELECT
    CASE
        WHEN ticket_count = 0 THEN 'No Tickets'
        WHEN ticket_count <= 3 THEN '1-3 Tickets'
        ELSE '4+ Tickets'
    END AS ticket_group,
    COUNT(*) AS customers,
    SUM(is_churned) AS churned
FROM (
    SELECT
        c.customer_id,
        COUNT(st.ticket_id) AS ticket_count,
        cs.is_churned
    FROM customers c
    LEFT JOIN support_tickets st
        ON c.customer_id = st.customer_id
    JOIN churn_status cs
        ON c.customer_id = cs.customer_id
    GROUP BY c.customer_id, cs.is_churned
) x
GROUP BY ticket_group;