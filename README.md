# Customer Churn Analysis

SQL-based analysis of telecom customer churn data to identify where churn is concentrated and examine patterns across customer groups.

The analysis explores churn behavior across:
- Contract types
- Customer tenure
- Payment methods
- Monthly charges
- Customer demographics
- Service usage

---

## Dataset

Dataset Source:  
[Kaggle - Telecom Customer Churn Dataset](https://www.kaggle.com/datasets/yeanzc/telco-customer-churn-ibm-dataset)

---

## Tools

- SQL
- MySQL

---

## Analysis Areas

- Overall churn distribution
- Churn by demographic groups
- Contract type and churn
- Tenure-based churn behavior
- Monthly charges vs churn
- Internet service patterns
- Payment method analysis
- Service combination analysis

---

## Key Findings

- Churn was highest among customers with month-to-month contracts.
- Customers with shorter tenure showed significantly higher churn rates.
- Electronic check payment users had comparatively higher churn.
- Higher monthly charges were associated with increased churn.
- Longer contracts and longer tenure were linked to stronger retention.

---

## Running the Queries

1. Download the dataset from Kaggle
2. Import the dataset into MySQL
3. Run:

```sql
sql/customer_churn_analysis.sql
```
