USE venkey;
SELECT COUNT(*) FROM online_retail;

SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;

TRUNCATE TABLE online_retail;

LOAD DATA LOCAL INFILE 'C:/Users/prabh/Downloads/archive/Online_Retail.csv'
INTO TABLE online_retail CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r'
IGNORE 1 LINES;

SELECT COUNT(*) FROM online_retail;
SELECT * FROM online_retail LIMIT 5;
SELECT SUM(Quantity * UnitPrice) AS total_revenue FROM online_retail WHERE Quantity > 0;
SELECT Country, ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM online_retail
WHERE Quantity > 0
GROUP BY Country
ORDER BY revenue DESC
LIMIT 5;
SELECT Description, SUM(Quantity) AS total_qty,
ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM online_retail
WHERE Quantity > 0
GROUP BY Description
ORDER BY revenue DESC
LIMIT 5;
SELECT DATE_FORMAT(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'), '%Y-%m') AS month,
ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM online_retail
WHERE Quantity > 0
GROUP BY month
ORDER BY month;
SELECT CustomerID, COUNT(DISTINCT InvoiceNo) AS orders,
ROUND(SUM(Quantity * UnitPrice), 2) AS spent
FROM online_retail
WHERE Quantity > 0 AND CustomerID IS NOT NULL AND CustomerID != ''
GROUP BY CustomerID
ORDER BY spent DESC
LIMIT 5;
SELECT COUNT(*) AS cancelled_rows,
ROUND(SUM(Quantity * UnitPrice), 2) AS cancelled_amount
FROM online_retail
WHERE InvoiceNo LIKE 'C%';
SELECT MAX(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i')) AS last_date
FROM online_retail;
SELECT CustomerID,
DATEDIFF('2011-12-10', MAX(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'))) AS recency,
COUNT(DISTINCT InvoiceNo) AS frequency,
ROUND(SUM(Quantity * UnitPrice), 2) AS monetary
FROM online_retail
WHERE Quantity > 0 AND CustomerID IS NOT NULL AND CustomerID != ''
GROUP BY CustomerID
ORDER BY monetary DESC
LIMIT 10;
CREATE OR REPLACE VIEW rfm_base AS
SELECT CustomerID,
DATEDIFF('2011-12-10', MAX(STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i'))) AS recency,
COUNT(DISTINCT InvoiceNo) AS frequency,
ROUND(SUM(Quantity * UnitPrice), 2) AS monetary
FROM online_retail
WHERE Quantity > 0 AND CustomerID IS NOT NULL AND CustomerID != ''
GROUP BY CustomerID;
select count(*) from rfm_base;
CREATE OR REPLACE VIEW rfm_scores AS
SELECT CustomerID, recency, frequency, monetary,
NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
FROM rfm_base;
select * from rfm_scores 
order by monetary 
DESC LIMIT 10;
CREATE OR REPLACE VIEW rfm_segments AS
SELECT *,
CASE
WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
WHEN r_score = 5 AND f_score <= 2 THEN 'New Customers'
WHEN f_score >= 4 THEN 'Loyal'
ELSE 'Regular'
END AS segment
FROM rfm_scores;
SELECT segment, COUNT(*) AS customers FROM rfm_segments 
GROUP BY segment 
ORDER BY customers DESC;