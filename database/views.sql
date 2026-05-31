USE customer_churn_db;

-- View 1: Complete customer profile with plan and churn status
CREATE OR REPLACE VIEW vw_customer_profile AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.gender,
    c.age,
    c.city,
    c.state,
    c.signup_date,
    sp.plan_name,
    sp.plan_category,
    sp.monthly_price,
    s.subscription_status,
    s.auto_renewal,
    cs.is_churned,
    cs.churn_date,
    cs.churn_reason
FROM customers c
JOIN subscriptions s 
    ON c.customer_id = s.customer_id
JOIN subscription_plans sp 
    ON s.plan_id = sp.plan_id
JOIN churn_status cs 
    ON c.customer_id = cs.customer_id;


-- View 2: Revenue summary per customer
CREATE OR REPLACE VIEW vw_customer_revenue AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(p.payment_id) AS total_payments,
    SUM(CASE WHEN p.payment_status = 'Success' THEN p.amount ELSE 0 END) AS total_revenue,
    SUM(CASE WHEN p.payment_status = 'Failed' THEN 1 ELSE 0 END) AS failed_payments
FROM customers c
LEFT JOIN payments p 
    ON c.customer_id = p.customer_id
GROUP BY c.customer_id, customer_name;


-- View 3: Customer usage summary
CREATE OR REPLACE VIEW vw_usage_summary AS
SELECT
    customer_id,
    COUNT(activity_id) AS activity_records,
    SUM(login_count) AS total_logins,
    ROUND(AVG(usage_hours), 2) AS avg_usage_hours,
    MAX(last_login_date) AS last_login_date
FROM usage_activity
GROUP BY customer_id;


-- View 4: Support ticket summary
CREATE OR REPLACE VIEW vw_support_summary AS
SELECT
    customer_id,
    COUNT(ticket_id) AS total_tickets,
    SUM(CASE WHEN ticket_status = 'Open' THEN 1 ELSE 0 END) AS open_tickets,
    ROUND(AVG(resolution_days), 2) AS avg_resolution_days,
    ROUND(AVG(satisfaction_score), 2) AS avg_satisfaction_score
FROM support_tickets
GROUP BY customer_id;


-- View 5: High-risk customers
CREATE OR REPLACE VIEW vw_high_risk_customers AS
SELECT
    cp.customer_id,
    cp.customer_name,
    cp.city,
    cp.plan_name,
    cp.subscription_status,
    cp.is_churned,
    COALESCE(us.total_logins, 0) AS total_logins,
    COALESCE(us.avg_usage_hours, 0) AS avg_usage_hours,
    COALESCE(cr.failed_payments, 0) AS failed_payments,
    COALESCE(ss.total_tickets, 0) AS total_tickets,
    COALESCE(ss.avg_satisfaction_score, 0) AS avg_satisfaction_score,
    CASE
        WHEN COALESCE(us.total_logins, 0) < 20 
             OR COALESCE(cr.failed_payments, 0) >= 2 
             OR COALESCE(ss.avg_satisfaction_score, 5) <= 2
        THEN 'High Risk'
        ELSE 'Low Risk'
    END AS risk_category
FROM vw_customer_profile cp
LEFT JOIN vw_usage_summary us 
    ON cp.customer_id = us.customer_id
LEFT JOIN vw_customer_revenue cr 
    ON cp.customer_id = cr.customer_id
LEFT JOIN vw_support_summary ss 
    ON cp.customer_id = ss.customer_id
WHERE cp.is_churned = 0;