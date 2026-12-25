
-- KPI 1 Total Credit Amount
SELECT CONCAT(ROUND(SUM(Amount)/1000000,2),' M') AS Total_Credit_Amount FROM cad
WHERE `Transaction Type` = 'Credit';

-- KPI 2 Total Debit Amount:
SELECT CONCAT(ROUND(SUM(Amount)/1000000,2),' M') AS Total_Debit_Amount FROM  cad
WHERE `Transaction Type` = 'Debit';

-- KPI 3 Credit to Debit Ratio
SELECT ROUND(SUM(CASE WHEN `Transaction Type` = 'Credit' THEN Amount ELSE 0 END)
	 /
	   SUM(CASE WHEN `Transaction Type` = 'Debit' THEN Amount ELSE 0 END),5) AS Credit_Debit_Ratio FROM cad;

-- KPI 4 Net Transaction Amount
SELECT ROUND( SUM(CASE WHEN `Transaction Type` = 'Credit' THEN Amount 
					   WHEN `Transaction Type` = 'Debit' THEN -Amount  
				  ELSE 0 END),5) AS Net_Transaction_Amount 
FROM cad;

-- KPI 5 Account Activity Ratio Number of transactions ÷ Account balance.
SELECT ROUND(COUNT(*) / SUM(BALANCE),8)  AS Account_Activity_Ratio  FROM cad;

-- KPI 6-Transactions per Day/Week/Month:
SELECT
    DATE(`Transaction Date`) AS Transaction_Day,
    COUNT(*) AS Total_Transactions
FROM cad
GROUP BY DATE(`Transaction Date`)
ORDER BY Transaction_Day;

-- KPI 6-Transactions per Day/Week/Month:
SELECT
    YEARWEEK(`Transaction Date`) AS Transaction_week,
    COUNT(*) AS Total_Transactions
FROM cad
GROUP BY  YEARWEEK(`Transaction Date`) 
ORDER BY Transaction_week;

-- KPI 6-Transactions per Day/Week/Month:
SELECT
    DATE_FORMAT(`Transaction Date`, "%Y-%m" ) AS Transaction_month,
    COUNT(*) AS Total_Transactions
FROM cad
GROUP BY  DATE_FORMAT(`Transaction Date`, "%Y-%m" )
ORDER BY Transaction_month;

-- 7-Total Transaction Amount by Branch
SELECT
    Branch,
    CONCAT(ROUND(SUM(Amount)/1000000,2),' M') AS Total_Transaction_Amount
FROM cad
GROUP BY Branch
ORDER BY Total_Transaction_Amount DESC;


-- KPI 8 Transaction Volume by Bank
SELECT 
    `Bank Name`, 
    CONCAT(ROUND(SUM(Amount)/1000000,2),' M') AS Total_Transaction_Volume 
FROM cad
GROUP BY `Bank Name`
ORDER BY Total_Transaction_Volume DESC;

-- KPI 9 Transaction Method Distribution
SELECT 
    `Transaction Method`, 
    COUNT(*) AS Transaction_Count,
    ROUND((COUNT(*) * 100.0) / (SELECT COUNT(*) FROM cad), 2) AS Percentage
FROM cad
GROUP BY `Transaction Method`
ORDER BY Transaction_Count DESC;

-- KPI 10 Branch Transaction Growth
WITH Monthly_Branch AS (
    SELECT 
        Branch,
        DATE_FORMAT(`Transaction Date`, '%Y-%m') AS Txn_Month,
        CONCAT(ROUND(SUM(Amount)/1000000,2),' M') AS Total_Amount
    FROM cad
    GROUP BY Branch, DATE_FORMAT(`Transaction Date`, '%Y-%m')
)
SELECT 
    Branch,
    Txn_Month,
    ROUND(Total_Amount, 2) AS Total_Amount,
    ROUND(
        ((Total_Amount - LAG(Total_Amount) OVER (PARTITION BY Branch ORDER BY Txn_Month)) 
        / LAG(Total_Amount) OVER (PARTITION BY Branch ORDER BY Txn_Month)) * 100, 2
    ) AS Growth_Percentage
FROM Monthly_Branch;

-- KPI 11 High-Risk Transaction Flag
SELECT 
    `customer name`,
    CASE 
        WHEN Amount > 3500 THEN 'High Risk'
        ELSE 'Normal'
    END AS Risk_Flag
FROM cad order by Amount desc ;

-- KPI 12 Suspicious Transaction Frequency
SELECT 
    DATE_FORMAT(`Transaction Date`, '%Y-%m') AS Period,
    COUNT(*) AS Suspicious_Transaction_Count
FROM cad
WHERE Amount > 3500
GROUP BY DATE_FORMAT(`Transaction Date`, '%Y-%m')
ORDER BY Period;

