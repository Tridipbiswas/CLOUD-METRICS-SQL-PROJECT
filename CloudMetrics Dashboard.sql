DROP TABLE IF EXISTS customerss;

CREATE TABLE customerss (
    customer_id INT PRIMARY KEY,
    company_name VARCHAR(100),
    industry VARCHAR(50),
    country VARCHAR(50),
    signup_date DATE
);


DROP TABLE IF EXISTS subscriptions;

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    customer_id INT,
    plan VARCHAR(20),
    monthly_fee NUMERIC(10,2),
    start_date DATE
);

DROP TABLE IF EXISTS monthly_usage;

CREATE TABLE monthly_usage (
    usage_id INT PRIMARY KEY,
    customer_id INT,
    usage_month DATE,
    active_users INT,
    api_calls BIGINT
);
DROP TABLE IF EXISTS support_tickets;

CREATE TABLE support_tickets (
    ticket_id INT PRIMARY KEY,
    customer_id INT,
    created_date DATE,
    priority VARCHAR(20),
    resolution_hours NUMERIC(10,2)
);
SELECT*FROM customerss;
SELECT*FROM subscriptions;
SELECT*FROM monthly_usage;
SELECT*FROM support_tickets;

COPY customerss
FROM 'D:\zzzzzzzzzz\PRACTICE\CUSTOMER.csv'
DELIMITER ','
CSV HEADER;
SELECT*FROM customerss;

COPY subscriptions
FROM 'D:\zzzzzzzzzz\PRACTICE\SUBSCRIPTION.csv'
DELIMITER ','
CSV HEADER;
SELECT*FROM subscriptions;


COPY monthly_usage
FROM 'D:\zzzzzzzzzz\PRACTICE\MONTH.csv'
DELIMITER ','
CSV HEADER;
SELECT*FROM monthly_usage;

COPY support_tickets
FROM 'D:\zzzzzzzzzz\PRACTICE\SUPPORT_TICKET.csv'
DELIMITER ','
CSV HEADER;
SELECT*FROM support_tickets;


SELECT*FROM customerss;
SELECT*FROM subscriptions;
SELECT*FROM monthly_usage;
SELECT*FROM support_tickets;


-- What is our Monthly Recurring Revenue (MRR)?
SELECT SUM(s.monthly_fee*m.active_users)AS "MRR" FROM subscriptions S JOIN monthly_usage m ON s.customer_id=m.customer_id;

-- Which customers contribute the most revenue?
SELECT s.subscription_id ,sum(s.monthly_fee*m.active_users) AS MOST_REVENUE FROM subscriptions s 
JOIN monthly_usage m ON s.customer_id=m.customer_id GROUP BY s.subscription_id ORDER BY MOST_REVENUE DESC LIMIT 1;

-- Revenue by industry?
SELECT c.industry,SUM(s.monthly_fee*m.active_users)AS REVENUE_NY_INDUSTRY FROM subscriptions S 
JOIN monthly_usage m ON s.customer_id=m.customer_id
JOIN customerss c ON s.customer_id=c.customer_id GROUP BY c.industry;

--Revenue by country?
SELECT c.country,SUM(s.monthly_fee*m.active_users)AS REVENUE_BY_country FROM subscriptions S 
JOIN monthly_usage m ON s.customer_id=m.customer_id
JOIN customerss c ON s.customer_id=c.customer_id GROUP BY c.country;


-- Product Usage
-- Which customers are growing fastest in active users?
SELECT customer_id ,SUM(active_users)  AS COUTOMERWISE_ACTIVEUSER FROM monthly_usage GROUP BY customer_id ORDER BY customer_id;

WITH usage_rank AS (
    SELECT 
        customer_id,
        usage_month,
        active_users,
        LAG(active_users) OVER (
            PARTITION BY customer_id 
            ORDER BY usage_month
        ) AS prev_users
    FROM monthly_usage
)
SELECT 
    customer_id,
    (active_users - prev_users) AS growth
FROM usage_rank
WHERE prev_users IS NOT NULL
ORDER BY growth DESC;

--Which customers have declining usage?
SELECT customer_id ,SUM(active_users)  AS COUTOMERWISE_ACTIVEUSER FROM monthly_usage GROUP BY customer_id 
ORDER BY COUTOMERWISE_ACTIVEUSER

WITH usage_rank AS (
    SELECT 
        customer_id,
        usage_month,
        active_users,
        LAG(active_users) OVER (
            PARTITION BY customer_id 
            ORDER BY usage_month
        ) AS prev_users
    FROM monthly_usage
)
SELECT 
    customer_id,
    (active_users - prev_users) AS change
FROM usage_rank
WHERE active_users < prev_users;

--Correlation between API calls and revenue?
SELECT m.api_calls, s.monthly_fee AS REVENUE FROM subscriptions S 
JOIN monthly_usage m ON s.customer_id=m.customer_id GROUP BY s.monthly_fee,api_calls ORDER BY api_calls;

SELECT 
    CORR(m.api_calls, s.monthly_fee) AS correlation
FROM monthly_usage m
JOIN subscriptions s 
ON m.customer_id = s.customer_id;


-- Which customers are at risk of churn?
--declining users
WITH usage_change AS (
    SELECT 
        customer_id,
        usage_month,
        active_users,
        LAG(active_users) OVER (
            PARTITION BY customer_id 
            ORDER BY usage_month
        ) AS prev_users
    FROM monthly_usage
)
SELECT 
    customer_id,
    (active_users - prev_users) AS usage_change
FROM usage_change
WHERE prev_users IS NOT NULL;

--9  many support tickets
SELECT 
    customer_id,
    COUNT(*) AS ticket_count,
    AVG(resolution_hours) AS AVG_resolution_hours
FROM support_tickets
GROUP BY customer_id;


--Average resolution time by priority.

SELECT 
    priority,
    AVG(resolution_hours) AS avg_resolution_time
FROM support_tickets
GROUP BY priority
ORDER BY avg_resolution_time DESC;
-- Top customers generating support workload.
SELECT 
    customer_id,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY customer_id
ORDER BY total_tickets DESC
LIMIT 5;

















