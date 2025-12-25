"""
================================================================================
Sample Data Generator for FinHealth Warehouse
================================================================================
Generates realistic financial behavior data for the dbt project.
Run this BEFORE running dbt to create source data.

Usage: python generate_sample_data.py
================================================================================
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import os

np.random.seed(42)

# Configuration
N_CUSTOMERS = 10000
N_MONTHS = 24
OUTPUT_DIR = 'seeds'

os.makedirs(OUTPUT_DIR, exist_ok=True)

print("🏗️  Generating FinHealth Sample Data...")
print("="*60)

# CUSTOMERS
print("\n📋 Generating customers...")
customers = []
for i in range(N_CUSTOMERS):
    age = np.random.choice([25, 35, 45, 55, 65], p=[0.25, 0.30, 0.25, 0.15, 0.05])
    age += np.random.randint(-5, 6)
    age = max(18, min(80, age))
    
    income_bracket = np.random.choice([1,2,3,4,5,6,7,8], 
        p=[0.08, 0.12, 0.15, 0.18, 0.20, 0.15, 0.08, 0.04])
    
    income_map = {1: 20000, 2: 35000, 3: 50000, 4: 65000,
                  5: 85000, 6: 110000, 7: 150000, 8: 250000}
    annual_income = income_map[income_bracket] * np.random.uniform(0.8, 1.2)
    
    customers.append({
        'customer_id': f'CUST_{i+1:06d}',
        'created_at': (datetime(2020, 1, 1) + timedelta(days=np.random.randint(0, 730))).strftime('%Y-%m-%d'),
        'age': age,
        'state': np.random.choice(['CA','TX','FL','NY','IL','PA','OH','GA','NC','MI']),
        'income_bracket': income_bracket,
        'annual_income': round(annual_income, 2),
        'education_level': np.random.choice(['HS','Some_College','Bachelors','Graduate'], p=[0.25, 0.30, 0.30, 0.15]),
        'employment_status': np.random.choice(['Employed','Self_Employed','Retired','Other'], p=[0.70, 0.15, 0.10, 0.05]),
        'updated_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    })

df_customers = pd.DataFrame(customers)
df_customers.to_csv(f'{OUTPUT_DIR}/raw_customers.csv', index=False)
print(f"   ✓ {len(df_customers):,} customers")

# PRODUCTS
print("\n📦 Generating products...")
products = [
    {'product_id': 'PROD_001', 'product_name': 'Basic Checking', 'product_type': 'Checking', 'monthly_fee': 0, 'credit_limit': 0},
    {'product_id': 'PROD_002', 'product_name': 'Premium Checking', 'product_type': 'Checking', 'monthly_fee': 12, 'credit_limit': 0},
    {'product_id': 'PROD_003', 'product_name': 'Savings Account', 'product_type': 'Savings', 'monthly_fee': 0, 'credit_limit': 0},
    {'product_id': 'PROD_004', 'product_name': 'High-Yield Savings', 'product_type': 'Savings', 'monthly_fee': 0, 'credit_limit': 0},
    {'product_id': 'PROD_005', 'product_name': 'Standard Credit Card', 'product_type': 'Credit', 'monthly_fee': 0, 'credit_limit': 5000},
    {'product_id': 'PROD_006', 'product_name': 'Rewards Credit Card', 'product_type': 'Credit', 'monthly_fee': 0, 'credit_limit': 10000},
    {'product_id': 'PROD_007', 'product_name': 'Premium Credit Card', 'product_type': 'Credit', 'monthly_fee': 95, 'credit_limit': 25000},
]
df_products = pd.DataFrame(products)
df_products.to_csv(f'{OUTPUT_DIR}/raw_products.csv', index=False)
print(f"   ✓ {len(df_products)} products")

# TRANSACTIONS
print("\n💳 Generating transactions...")
transactions = []
start_date = datetime(2022, 1, 1)
categories = ['Groceries', 'Dining', 'Shopping', 'Utilities', 'Entertainment', 'Travel', 'Healthcare', 'Other']

for cust in customers:
    income = cust['annual_income']
    monthly_income = income / 12
    spending_ratio = np.random.uniform(0.6, 1.1)
    
    for month_offset in range(N_MONTHS):
        month_date = start_date + timedelta(days=30 * month_offset)
        n_txns = np.random.poisson(15)
        
        for _ in range(n_txns):
            txn_date = month_date + timedelta(days=np.random.randint(0, 28))
            txn_type = np.random.choice(['Purchase', 'Payment', 'Transfer', 'ATM', 'Fee'], p=[0.55, 0.22, 0.12, 0.08, 0.03])
            
            if txn_type == 'Purchase':
                amount = -abs(np.random.exponential(monthly_income * 0.025 * spending_ratio))
            elif txn_type == 'Payment':
                amount = abs(np.random.exponential(monthly_income * 0.04))
            elif txn_type == 'Transfer':
                amount = np.random.choice([-1, 1]) * abs(np.random.exponential(400))
            elif txn_type == 'ATM':
                amount = -abs(np.random.choice([20, 40, 60, 100, 200]))
            else:
                amount = -abs(np.random.choice([5, 12, 25, 35]))
            
            transactions.append({
                'transaction_id': f'TXN_{len(transactions)+1:010d}',
                'customer_id': cust['customer_id'],
                'transaction_date': txn_date.strftime('%Y-%m-%d'),
                'transaction_type': txn_type,
                'amount': round(amount, 2),
                'category': np.random.choice(categories),
                'is_recurring': np.random.choice([1, 0], p=[0.12, 0.88])
            })

df_transactions = pd.DataFrame(transactions)
df_transactions.to_csv(f'{OUTPUT_DIR}/raw_transactions.csv', index=False)
print(f"   ✓ {len(df_transactions):,} transactions")

# FINANCIAL SURVEYS
print("\n📊 Generating financial surveys...")
surveys = []
for cust in customers:
    edu_boost = {'HS': 0, 'Some_College': 0.1, 'Bachelors': 0.2, 'Graduate': 0.3}
    boost = edu_boost.get(cust['education_level'], 0)
    
    survey = {
        'survey_id': f'SURV_{cust["customer_id"]}',
        'customer_id': cust['customer_id'],
        'survey_date': (datetime(2023, 6, 1) + timedelta(days=np.random.randint(0, 180))).strftime('%Y-%m-%d'),
    }
    
    base_probs = {'M4': 0.83, 'M6': 0.35, 'M7': 0.58, 'M8': 0.28, 'M9': 0.75, 'M10': 0.52, 'M31': 0.48}
    for q in base_probs:
        prob = min(0.95, base_probs[q] + boost + np.random.normal(0, 0.1))
        survey[f'{q}_correct'] = 1 if np.random.random() < prob else 0
    
    surveys.append(survey)

df_surveys = pd.DataFrame(surveys)
df_surveys.to_csv(f'{OUTPUT_DIR}/raw_financial_surveys.csv', index=False)
print(f"   ✓ {len(df_surveys):,} surveys")

# ACCOUNT BALANCES
print("\n💰 Generating account balances...")
balances = []
for cust in customers:
    income = cust['annual_income']
    checking = np.random.uniform(500, income * 0.08)
    savings = np.random.uniform(0, income * 0.25)
    credit_balance = np.random.uniform(0, 4000)
    credit_limit = np.random.choice([2000, 5000, 10000, 15000, 25000])
    
    for month_offset in range(N_MONTHS):
        month_date = start_date + timedelta(days=30 * month_offset)
        checking = max(0, checking + np.random.normal(80, 400))
        savings = max(0, savings + np.random.normal(40, 150))
        credit_balance = max(0, min(credit_balance + np.random.normal(0, 250), credit_limit))
        
        balances.append({
            'balance_id': f'BAL_{len(balances)+1:010d}',
            'customer_id': cust['customer_id'],
            'snapshot_date': month_date.strftime('%Y-%m-%d'),
            'checking_balance': round(checking, 2),
            'savings_balance': round(savings, 2),
            'credit_balance': round(credit_balance, 2),
            'credit_limit': credit_limit,
            'credit_utilization': round(credit_balance / credit_limit, 4) if credit_limit > 0 else 0
        })

df_balances = pd.DataFrame(balances)
df_balances.to_csv(f'{OUTPUT_DIR}/raw_account_balances.csv', index=False)
print(f"   ✓ {len(df_balances):,} balance records")

# PAYMENT HISTORY
print("\n📅 Generating payment history...")
payments = []
for cust in customers:
    on_time_rate = np.random.beta(8, 2)
    for month_offset in range(N_MONTHS):
        month_date = start_date + timedelta(days=30 * month_offset)
        if np.random.random() < 0.85:
            is_on_time = np.random.random() < on_time_rate
            days_late = 0 if is_on_time else np.random.choice([1, 5, 15, 30, 60], p=[0.4, 0.3, 0.15, 0.10, 0.05])
            amount_due = round(np.random.uniform(100, 2000), 2)
            
            payments.append({
                'payment_id': f'PAY_{len(payments)+1:010d}',
                'customer_id': cust['customer_id'],
                'due_date': (month_date + timedelta(days=15)).strftime('%Y-%m-%d'),
                'payment_date': (month_date + timedelta(days=15 + int(days_late))).strftime('%Y-%m-%d'),
                'payment_type': 'Credit_Card',
                'amount_due': amount_due,
                'amount_paid': round(amount_due * np.random.uniform(0.8, 1.2), 2),
                'is_on_time': is_on_time,
                'days_late': days_late
            })

df_payments = pd.DataFrame(payments)
df_payments.to_csv(f'{OUTPUT_DIR}/raw_payment_history.csv', index=False)
print(f"   ✓ {len(df_payments):,} payment records")

print("\n" + "="*60)
print("✅ DATA GENERATION COMPLETE!")
print("="*60)
total = len(df_customers) + len(df_products) + len(df_transactions) + len(df_surveys) + len(df_balances) + len(df_payments)
print(f"Total records: {total:,}")
print("\nNext: cd finhealth_warehouse && dbt seed && dbt run")
