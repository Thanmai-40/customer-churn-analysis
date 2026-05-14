-- First look into the dataset
SELECT * 
FROM telco_customer_churn
LIMIT 10;

-- Customers -> services -> billing -> tenure -> retention/churn

SELECT COUNT(Count) FROM telco_customer_churn;

DESCRIBE telco_customer_churn;

SHOW WARNINGS;

SHOW CREATE TABLE telco_customer_churn;

SELECT COUNT(*), COUNT(DISTINCT CustomerID) FROM telco_customer_churn; -- Each customer is unique

-- DATA VALIDATION

-- Checking inconsistencies in category variables
SELECT DISTINCT(Contract)
FROM telco_customer_churn;
SELECT DISTINCT(InternetService)
FROM telco_customer_churn;
SELECT DISTINCT(ChurnLabel)
FROM telco_customer_churn;
SELECT DISTINCT(PhoneService)
FROM telco_customer_churn;
SELECT DISTINCT(PaymentMethod)
FROM telco_customer_churn;

-- Check Duplicates
SELECT CustomerID, Count(*)
FROM telco_customer_churn
GROUP BY CustomerID
HAVING COUNT(*) > 1;  -- Each customer is unique

-- Missing values
SELECT
SUM(CASE WHEN MonthlyCharges IS NULL THEN 1 ELSE 0 END) AS missing_monthly,
SUM(CASE WHEN TenureMonths IS NULL THEN 1 ELSE 0 END) AS missing_tenure,
SUM(CASE WHEN TotalCharges = ' ' THEN 1 ELSE 0 END) AS blank_total
FROM telco_customer_churn;

-- Logical relationships
SELECT *
FROM telco_customer_churn
WHERE PhoneService = 'No'
AND MultipleLines != 'No phone service';

SELECT *
FROM telco_customer_churn
WHERE InternetService = 'No'
AND OnlineSecurity NOT IN ('No internet service'); -- Other columns too like OnlineBackup, DeviceProtection, TechSupport, StreamingTV, StreamingMovies

-- Numeric relationships
SELECT AVG(ABS((MonthlyCharges * TenureMonths) - TotalCharges))
FROM telco_customer_churn
WHERE TotalCharges != ' ';

-- Value ranges
SELECT MIN(TenureMonths), MAX(TenureMonths)
FROM telco_customer_churn;

SELECT MIN(MonthlyCharges), MAX(MonthlyCharges)
FROM telco_customer_churn;

-- BASLINE METRICS

-- Churn distribution
SELECT COUNT(*) AS total_customers, 
SUM(ChurnValue) AS churn_customers, 
SUM(CASE WHEN ChurnValue = 0 THEN 1 ELSE 0 END) AS retention_customers
FROM telco_customer_churn;

SELECT ChurnLabel, COUNT(*)
FROM telco_customer_churn
GROUP BY ChurnLabel;

-- Churn Rate 
SELECT SUM(ChurnValue) / COUNT(*) AS churn_rate
FROM telco_customer_churn;

-- Retention Rate
SELECT SUM(CASE WHEN ChurnValue = 0 THEN 1 ELSE 0 END) / COUNT(*) AS retention_rate
FROM telco_customer_churn;

-- Average Tenure
SELECT AVG(TenureMonths) AS avg_tenure
FROM telco_customer_churn;

-- Average Monthly Charges
SELECT AVG(MonthlyCharges) AS avg_monthly_charges
FROM telco_customer_churn;

-- Average Total Charges
SELECT AVG(TotalCharges) AS avg_total_charges
FROM telco_customer_churn;

-- SEGMENTATION ANALYSIS (making groups by churn to see where it is concentrated)
-- Churn rate overall or basline churn is 0.2654 which is around ~26% and total customers with churn is 1869 (i.e, ~26%)

-- Contract type
SELECT Contract, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY Contract; 
-- month-to-month -> 0.4271 ~42% which is much higher than the churn rate ~26
-- one-year -> 0.1127 ~11% which is moderate comapared to basline churn rate ~26
-- two-year -> 0.0283 ~2%-3% which is much lower compared to basline churn rate ~26

-- Payment Method
SELECT PaymentMethod, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY PaymentMethod;
-- Electronic check -> 0.4529 ~45% -> high churn
-- Mailed check -> 0.1911 -> 19% -> moderate churn
-- Bank transfer (automatic) -> 0.1671 ~16% -> low churn
-- Credit card (automatic) -> 0.1524 ~15% -> low churn

-- Internet Service Type
SELECT InternetService, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY InternetService;
-- Fiber Optic -> 0.4189 ~41-42% -> higher churn in this group
-- DSL -> 0.1896 ~18%-19% -> moderate churn in this group
-- No (No internet service) -> 0.0740 ~7% -> very low churn in this group

-- Senior Citizen 
SELECT SeniorCitizen, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY SeniorCitizen;
-- Yes -> 0.4168 ~41% -> High churn rate
-- No -> 0.2361 ~23% -> Moderate churn rate

-- Partner
SELECT Partner, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY Partner;
-- No -> 0.3296 ~32-33% -> A little higher churn rate
-- Yes -> 0.1966 ~19% -> Moderate churn rate

-- Dependents
SELECT Dependents, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY Dependents;
-- No -> 0.3255 ~32% -> A little higher churn rate
-- Yes -> 0.0652 ~6% -> Very less churn rate

-- Phone Service 
SELECT PhoneService, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY PhoneService; -- Very little difference, which doesn't tell much either individually or the group itself
-- Yes -> 0.2671 ~26% -> close to the basline rate
-- No -> 0.2493 ~24-25% -> close to the basline rate

-- Gender
SELECT Gender, SUM(ChurnValue) AS churn_customers, SUM(ChurnValue)/COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY Gender; -- Not much difference
-- Male -> 0.2616 ~26% -> close to the basline rate
-- Female -> 0.2692 ~26%-27% -> close to the basline rate

-- LIFECYCLE ANALYSIS of customers
SELECT CASE WHEN TenureMonths <= 12 THEN 'Early'
            WHEN TenureMonths <= 36 THEN 'Mid'
            ELSE 'Long'
       END AS tenure_stage,
       COUNT(*) AS Customers,
       SUM(ChurnValue) AS churn_customers,
       SUM(ChurnValue) / COUNT(*) AS churn_rate
FROM telco_customer_churn
GROUP BY tenure_stage;
-- Early tenure stage i.e, 0-12 months has churn rate of 0.4744 ~47%
-- Mid tenure stage i.e, 13-32 months has churn rate of 0.2554 ~25%
-- Long tenure stage i.e, 37+ months has churn rate of 0.1193 ~11-12%

-- INTERACTION ANALYSIS (Contract x Tenure)
SELECT 
CASE WHEN TenureMonths <= 12 THEN 'Early'
            WHEN TenureMonths <= 36 THEN 'Mid'
            ELSE 'Long'
       END AS tenure_stage,
       Contract,
       COUNT(*) AS total_customers,
       SUM(ChurnValue) AS churn_customers,
       SUM(ChurnValue) / COUNT(*) AS churn_rate       
FROM telco_customer_churn
GROUP BY tenure_stage, Contract
ORDER BY tenure_stage, Contract;

/* Tenure stage 
Early -> Month-to-month customers have very high churn rate ~51% (0.5135), One year have ~10% and two year have 0% churn
Mid -> Month-to-month customers have moderate churn rate ~35% (0.3565), One year have ~8% and two year have 1% churn
Long -> Month-to-month customers have moderate churn rate ~29% (0.2964), One year hace ~12-13% and two year have 3% churn
Contract
Month-to-month contract have high churn rates in the early stages and decreases the longer the customers stay
One year contract have low churn rates but increases as the tenure is longer
Two year contract have very low churn rates but increases a bit the longer the tenure is
*/

-- FINAL INSIGHT
-- Churn is highest among early-stage customers, particularly those on month-to-month contracts,
-- and decreases as customers stay longer or move to longer-term contracts.

-- Just a small add-on detail if I want to say
SELECT 
CASE WHEN TenureMonths <= 12 THEN 'Early'
            WHEN TenureMonths <= 36 THEN 'Mid'
            ELSE 'Long'
       END AS tenure_stage,
       PaymentMethod,
       COUNT(*) AS total_customers,
       SUM(ChurnValue) AS churn_customers,
       SUM(ChurnValue) / COUNT(*) AS churn_rate       
FROM telco_customer_churn
GROUP BY tenure_stage, PaymentMethod
ORDER BY tenure_stage, PaymentMethod; -- automatic payment methods have less churn compared to electronic check 