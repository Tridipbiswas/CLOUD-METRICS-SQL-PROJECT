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
SELECT*FROM support_tickets

-- 5 Which customers are growing fastest in active users?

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

WITH CTE AS(
SELECT customer_id ,usage_month,active_users,LAG(active_users)
OVER(PARTITION BY customer_id ORDER BY customer_id) AS PRE_USERS FROM monthly_usage
)
SELECT customer_id,active_users-PRE_USERS AS GROWTH FROM CTE WHERE PRE_USERS IS NOT NULL ORDER BY GROWTH DESC;

--6  Which customers have declining usage?
SELECT*FROM monthly_usage;
WITH CTE AS
(
SELECT customer_id,active_users ,LAG(active_users) OVER(PARTITION BY customer_id 
ORDER BY usage_month) AS PREV_USER FROM monthly_usage
)

SELECT customer_id,active_users-PREV_USER AS GROWTH FROM CTE WHERE PREV_USER IS NOT NULL AND active_users<PREV_USER ;

--7  Correlation between API calls and revenue
SELECT CORR(s.monthly_fee,m.api_calls) AS CORELATION 
FROM subscriptions s JOIN monthly_usage m ON s.customer_id=m.customer_id;

--9  many support tickets
SELECT customer_id,COUNT(*) AS TICKET_COUNT FROM support_tickets GROUP BY customer_id ORDER BY customer_id;

--11   Average resolution time by priority.
SELECT priority,COUNT(*) AS TICKET_COUNT,ROUND(AVG(resolution_hours),2) FROM support_tickets GROUP BY priority
  -- Top customers generating support workload
SELECT customer_id,COUNT(*) AS TICKET_COUNT FROM support_tickets GROUP BY customer_id ORDER BY TICKET_COUNT DESC;

--10  slow ticket resolution

WITH CTE AS(
SELECT customer_id,active_users-LAG(active_users)OVER(PARTITION BY customer_id ORDER BY customer_id )  
AS GROWTH_RATE FROM monthly_usage
),
CTTE AS(

SELECT customer_id,AVG (GROWTH_RATE) AS AVG_GRWOTHRATE FROM CTE 
WHERE GROWTH_RATE  IS NOT NULL GROUP BY customer_id
),
TRCKET AS(

SELECT customer_id,COUNT(*)AS TICKET_COUNT,AVG(resolution_hours) AS AVER_RESOLUTION
FROM support_tickets GROUP BY customer_id
)
SELECT c.customer_id,c.AVG_GRWOTHRATE,t.TICKET_COUNT,t.AVER_RESOLUTION,
CASE WHEN c.AVG_GRWOTHRATE<0 AND t.TICKET_COUNT>=2 AND t.AVER_RESOLUTION>10 THEN 'HIGH_RISK'
WHEN c.AVG_GRWOTHRATE<0 OR t.TICKET_COUNT>=2 OR t.AVER_RESOLUTION>10 THEN 'MEDIUM_RISK'
ELSE 'LOW_RISK'
END AS CHUNK_RISK
FROM CTTE C JOIN TRCKET t ON c.customer_id=t.customer_id


















  
