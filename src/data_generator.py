# =====================================================
# Customer Churn SQL Analysis Project
# Data Generator Script
# =====================================================
# This script generates realistic sample data for:
# customers, subscriptions, payments, usage activity,
# support tickets, and churn status.
#
# IMPORTANT:
# It overwrites database/sample_data.sql every time,
# so duplicate data will not be generated.
# =====================================================

import random
from datetime import date, timedelta


# -----------------------------
# Sample values for fake data
# -----------------------------

first_names = [
    "Aarav", "Vivaan", "Aditya", "Sahil", "Rohan",
    "Neha", "Ananya", "Priya", "Isha", "Kavya"
]

last_names = [
    "Sharma", "Patel", "Gupta", "Verma", "Mehta",
    "Khan", "Joshi", "Reddy", "Nair", "Singh"
]

cities = [
    ("Pune", "Maharashtra"),
    ("Mumbai", "Maharashtra"),
    ("Delhi", "Delhi"),
    ("Bengaluru", "Karnataka"),
    ("Hyderabad", "Telangana"),
    ("Chennai", "Tamil Nadu")
]

churn_reasons = [
    "High Price",
    "Poor Service",
    "Low Usage",
    "Competitor Offer",
    "Payment Issues",
    "Other"
]

issue_types = [
    "Billing",
    "Technical",
    "Service Quality",
    "Account",
    "Other"
]

payment_methods = [
    "UPI",
    "Credit Card",
    "Debit Card",
    "Net Banking",
    "Wallet"
]


# -----------------------------
# Helper function for dates
# -----------------------------

def random_date(start_date, end_date):
    """Return a random date between start_date and end_date."""
    days_between = (end_date - start_date).days
    random_days = random.randint(0, days_between)
    return start_date + timedelta(days=random_days)


# -----------------------------
# Main data generation
# -----------------------------

sql = []

sql.append("-- Auto-generated customer churn sample data")
sql.append("USE customer_churn_db;")
sql.append("")

customer_count = 300

for customer_id in range(1, customer_count + 1):
    first = random.choice(first_names)
    last = random.choice(last_names)
    gender = random.choice(["Male", "Female", "Other"])
    age = random.randint(18, 60)
    city, state = random.choice(cities)
    signup_date = random_date(date(2023, 1, 1), date(2025, 12, 31))

    email = f"{first.lower()}.{last.lower()}{customer_id}@example.com"
    phone = f"9{random.randint(100000000, 999999999)}"

    # Insert customer
    sql.append(
        "INSERT INTO customers "
        "(first_name, last_name, gender, age, city, state, country, signup_date, email, phone) "
        f"VALUES ('{first}', '{last}', '{gender}', {age}, '{city}', '{state}', "
        f"'India', '{signup_date}', '{email}', '{phone}');"
    )

    # Every customer gets one subscription
    plan_id = random.randint(1, 5)

    subscription_status = random.choices(
        ["Active", "Cancelled", "Expired"],
        weights=[70, 20, 10]
    )[0]

    start_date = signup_date

    if subscription_status == "Active":
        end_date_value = "NULL"
    else:
        end_date = random_date(start_date, date(2026, 5, 1))
        end_date_value = f"'{end_date}'"

    auto_renewal = random.choice([0, 1])

    sql.append(
        "INSERT INTO subscriptions "
        "(customer_id, plan_id, start_date, end_date, subscription_status, auto_renewal) "
        f"VALUES ({customer_id}, {plan_id}, '{start_date}', {end_date_value}, "
        f"'{subscription_status}', {auto_renewal});"
    )

    # Subscription id matches customer id because each customer has one subscription
    subscription_id = customer_id

    plan_amounts = {
        1: 299,
        2: 499,
        3: 799,
        4: 1999,
        5: 6999
    }

    amount = plan_amounts[plan_id]

    # Generate multiple payment records
    for _ in range(random.randint(2, 6)):
        payment_date = random_date(start_date, date(2026, 5, 1))
        payment_status = random.choices(
            ["Success", "Failed", "Pending"],
            weights=[80, 15, 5]
        )[0]
        payment_method = random.choice(payment_methods)

        sql.append(
            "INSERT INTO payments "
            "(customer_id, subscription_id, payment_date, amount, payment_method, payment_status) "
            f"VALUES ({customer_id}, {subscription_id}, '{payment_date}', {amount}, "
            f"'{payment_method}', '{payment_status}');"
        )

    # Generate usage activity records
    for _ in range(random.randint(3, 8)):
        activity_date = random_date(start_date, date(2026, 5, 1))
        login_count = random.randint(0, 30)
        usage_hours = round(random.uniform(0, 80), 2)

        sql.append(
            "INSERT INTO usage_activity "
            "(customer_id, activity_date, login_count, usage_hours, last_login_date) "
            f"VALUES ({customer_id}, '{activity_date}', {login_count}, {usage_hours}, "
            f"'{activity_date}');"
        )

    # Generate support tickets
    for _ in range(random.randint(0, 3)):
        ticket_date = random_date(start_date, date(2026, 5, 1))
        issue_type = random.choice(issue_types)
        ticket_status = random.choice(["Open", "Resolved", "Closed"])
        resolution_days = random.randint(0, 10)
        satisfaction_score = random.randint(1, 5)

        sql.append(
            "INSERT INTO support_tickets "
            "(customer_id, issue_type, ticket_date, ticket_status, resolution_days, satisfaction_score) "
            f"VALUES ({customer_id}, '{issue_type}', '{ticket_date}', '{ticket_status}', "
            f"{resolution_days}, {satisfaction_score});"
        )

    # Generate exactly ONE churn record per customer
    if subscription_status in ["Cancelled", "Expired"]:
        is_churned = 1
    else:
        is_churned = random.choices([0, 1], weights=[90, 10])[0]

    if is_churned == 1:
        churn_date = random_date(start_date, date(2026, 5, 1))
        churn_date_value = f"'{churn_date}'"
        churn_reason_value = f"'{random.choice(churn_reasons)}'"
    else:
        churn_date_value = "NULL"
        churn_reason_value = "NULL"

    sql.append(
        "INSERT INTO churn_status "
        "(customer_id, is_churned, churn_date, churn_reason) "
        f"VALUES ({customer_id}, {is_churned}, {churn_date_value}, {churn_reason_value});"
    )


# -----------------------------
# Write SQL file
# -----------------------------
# "w" means overwrite the file completely.
# This prevents duplicate data from being appended.

with open("database/sample_data.sql", "w", encoding="utf-8") as file:
    file.write("\n".join(sql))

print("Clean sample data generated successfully in database/sample_data.sql")
print(f"Total customers generated: {customer_count}")