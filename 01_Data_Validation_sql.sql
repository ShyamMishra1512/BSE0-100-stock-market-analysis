-- Query 1: Check total stock records

SELECT COUNT(*)
FROM Stock_prices;

-- Count unique companies

SELECT COUNT(DISTINCT Company)
FROM Stock_prices;

-- Check the number of records for each company

SELECT
    Company,
    COUNT(*) AS Total_Records
FROM Stock_prices
GROUP BY Company
ORDER BY Total_Records ASC;

-- Check duplicate records for the same company and date

SELECT
    Company,
    Date,
    COUNT(*) AS Duplicate_Count
FROM Stock_prices
GROUP BY Company, Date
HAVING COUNT(*) > 1;

-- Count missing closing prices

SELECT COUNT(*)
FROM Stock_prices
WHERE Closing_Price IS NULL;

-- Identify companies with missing closing prices

SELECT
    Company,
    COUNT(*) AS Missing_Records
FROM Stock_prices
WHERE Closing_Price IS NULL
GROUP BY Company;

-- Check missing values in all price columns

SELECT
    SUM(CASE WHEN "Opening Price" IS NULL THEN 1 ELSE 0 END) AS Missing_Opening,
    SUM(CASE WHEN Highest_Price IS NULL THEN 1 ELSE 0 END) AS Missing_Highest,
    SUM(CASE WHEN Lowest_Price IS NULL THEN 1 ELSE 0 END) AS Missing_Lowest,
    SUM(CASE WHEN Closing_Price IS NULL THEN 1 ELSE 0 END) AS Missing_Closing
FROM Stock_prices;

SELECT name
FROM sqlite_master
WHERE type = 'table';