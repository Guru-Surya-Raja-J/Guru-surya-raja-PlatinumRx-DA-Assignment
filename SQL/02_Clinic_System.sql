-- =============================================
-- 1. SCHEMA SETUP & DATA INSERTION
-- =============================================

CREATE TABLE clinics (
    cid VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100)
);

CREATE TABLE customer (
    uid VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(15)
);

CREATE TABLE clinic_sales (
    oid VARCHAR(50) PRIMARY KEY,
    uid VARCHAR(50),
    cid VARCHAR(50),
    amount DECIMAL(10, 2),
    datetime DATETIME,
    sales_channel VARCHAR(50),
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

CREATE TABLE expenses (
    eid VARCHAR(50) PRIMARY KEY,
    cid VARCHAR(50),
    description TEXT,
    amount DECIMAL(10, 2),
    datetime DATETIME,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

-- Insert Sample Data [cite: 23, 25, 27, 29]
INSERT INTO clinics VALUES ('cnc-0100001', 'XYZ clinic', 'lorem', 'ipsum', 'dolor');
INSERT INTO customer VALUES ('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX');
INSERT INTO clinic_sales VALUES ('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodat');
INSERT INTO expenses VALUES ('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557, '2021-09-23 07:36:48');

-- =============================================
-- 2. SOLUTIONS FOR PART B
-- =============================================

-- Q1: Revenue from each sales channel in a given year (e.g., 2021) [cite: 17]
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE strftime('%Y', datetime) = '2021'
GROUP BY sales_channel;

-- Q2: Top 10 most valuable customers for a given year [cite: 18]
SELECT uid, SUM(amount) AS total_spent
FROM clinic_sales
WHERE strftime('%Y', datetime) = '2021'
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- Q3: Month-wise Revenue, Expense, Profit, and Status [cite: 19]
WITH MonthlyRevenue AS (
    SELECT strftime('%m', datetime) AS month, SUM(amount) AS rev
    FROM clinic_sales WHERE strftime('%Y', datetime) = '2021' GROUP BY 1
),
MonthlyExpenses AS (
    SELECT strftime('%m', datetime) AS month, SUM(amount) AS exp
    FROM expenses WHERE strftime('%Y', datetime) = '2021' GROUP BY 1
)
SELECT 
    r.month, r.rev AS revenue, COALESCE(e.exp, 0) AS expense,
    (r.rev - COALESCE(e.exp, 0)) AS profit,
    CASE WHEN (r.rev - COALESCE(e.exp, 0)) > 0 THEN 'Profitable' ELSE 'Not-Profitable' END AS status
FROM MonthlyRevenue r
LEFT JOIN MonthlyExpenses e ON r.month = e.month;

-- Q4: For each city, find the most profitable clinic for a given month [cite: 20]
WITH CityClinicProfit AS (
    SELECT c.city, c.clinic_name, SUM(s.amount) AS profit,
           RANK() OVER(PARTITION BY c.city ORDER BY SUM(s.amount) DESC) as rnk
    FROM clinic_sales s
    JOIN clinics c ON s.cid = c.cid
    WHERE strftime('%m', s.datetime) = '09' AND strftime('%Y', s.datetime) = '2021'
    GROUP BY 1, 2
)
SELECT city, clinic_name, profit FROM CityClinicProfit WHERE rnk = 1;

-- Q5: For each state, find the second least profitable clinic for a given month [cite: 21]
WITH StateClinicProfit AS (
    SELECT c.state, c.clinic_name, SUM(s.amount) AS profit,
           RANK() OVER(PARTITION BY c.state ORDER BY SUM(s.amount) ASC) as rnk
    FROM clinic_sales s
    JOIN clinics c ON s.cid = c.cid
    WHERE strftime('%m', s.datetime) = '09' AND strftime('%Y', s.datetime) = '2021'
    GROUP BY 1, 2
)
SELECT state, clinic_name, profit FROM StateClinicProfit WHERE rnk = 2;