-- =====================================================
-- Customer Churn SQL Analysis Project
-- Advanced Database Schema
-- =====================================================

DROP DATABASE IF EXISTS customer_churn_db;
CREATE DATABASE customer_churn_db;
USE customer_churn_db;

-- =====================================================
-- 1. Customers Table
-- =====================================================

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    age INT NOT NULL CHECK (age >= 18),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) DEFAULT 'India',
    signup_date DATE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =====================================================
-- 2. Subscription Plans Table
-- =====================================================

CREATE TABLE subscription_plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL,
    plan_category ENUM('Basic', 'Standard', 'Premium', 'Enterprise') NOT NULL,
    monthly_price DECIMAL(10,2) NOT NULL CHECK (monthly_price >= 0),
    contract_duration_months INT NOT NULL CHECK (contract_duration_months > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 3. Subscriptions Table
-- =====================================================

CREATE TABLE subscriptions (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    subscription_status ENUM('Active', 'Expired', 'Cancelled') NOT NULL,
    auto_renewal BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_subscription_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_subscription_plan
        FOREIGN KEY (plan_id)
        REFERENCES subscription_plans(plan_id)
        ON DELETE RESTRICT
);

-- =====================================================
-- 4. Payments Table
-- =====================================================

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    subscription_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    payment_method ENUM('UPI', 'Credit Card', 'Debit Card', 'Net Banking', 'Wallet') NOT NULL,
    payment_status ENUM('Success', 'Failed', 'Pending') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_payment_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES subscriptions(subscription_id)
        ON DELETE CASCADE
);

-- =====================================================
-- 5. Usage Activity Table
-- =====================================================

CREATE TABLE usage_activity (
    activity_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    activity_date DATE NOT NULL,
    login_count INT DEFAULT 0 CHECK (login_count >= 0),
    usage_hours DECIMAL(8,2) DEFAULT 0 CHECK (usage_hours >= 0),
    last_login_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_usage_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE CASCADE
);

-- =====================================================
-- 6. Support Tickets Table
-- =====================================================

CREATE TABLE support_tickets (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    issue_type ENUM('Billing', 'Technical', 'Service Quality', 'Account', 'Other') NOT NULL,
    ticket_date DATE NOT NULL,
    ticket_status ENUM('Open', 'Resolved', 'Closed') NOT NULL,
    resolution_days INT CHECK (resolution_days >= 0),
    satisfaction_score INT CHECK (satisfaction_score BETWEEN 1 AND 5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_ticket_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE CASCADE
);

-- =====================================================
-- 7. Churn Status Table
-- =====================================================

CREATE TABLE churn_status (
    churn_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL UNIQUE,
    is_churned BOOLEAN NOT NULL,
    churn_date DATE,
    churn_reason ENUM('High Price', 'Poor Service', 'Low Usage', 'Competitor Offer', 'Payment Issues', 'Other'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_churn_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE CASCADE
);

-- =====================================================
-- Indexes for Faster Analysis
-- =====================================================

CREATE INDEX idx_customer_city ON customers(city);
CREATE INDEX idx_customer_signup_date ON customers(signup_date);
CREATE INDEX idx_subscription_status ON subscriptions(subscription_status);
CREATE INDEX idx_payment_status ON payments(payment_status);
CREATE INDEX idx_usage_date ON usage_activity(activity_date);
CREATE INDEX idx_ticket_status ON support_tickets(ticket_status);
CREATE INDEX idx_churn_status ON churn_status(is_churned);