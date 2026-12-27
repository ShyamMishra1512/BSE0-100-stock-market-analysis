WITH PriceDates AS (
    SELECT
        Company,
        MIN(CASE WHEN Closing_Price IS NOT NULL THEN Date END) AS FirstDate,
        MAX(CASE WHEN Closing_Price IS NOT NULL THEN Date END) AS LastDate
    FROM Stock_prices_cleaned
    GROUP BY Company
),
CompanyReturns AS (
    SELECT
        Company,
        FirstDate,
        LastDate,
        (SELECT Closing_Price
         FROM Stock_prices_cleaned s
         WHERE s.Company = p.Company
           AND s.Date = p.FirstDate
           AND s.Closing_Price IS NOT NULL
         LIMIT 1) AS FirstPrice,
        (SELECT Closing_Price
         FROM Stock_prices_cleaned s
         WHERE s.Company = p.Company
           AND s.Date = p.LastDate
           AND s.Closing_Price IS NOT NULL
         LIMIT 1) AS LastPrice
    FROM PriceDates p
)
SELECT
    Company,
    FirstDate,
    LastDate,
    ROUND(FirstPrice, 2) AS FirstPrice,
    ROUND(LastPrice, 2) AS LastPrice,
    ROUND((LastPrice - FirstPrice) * 100.0 / FirstPrice, 2) AS Overall_Return_Percent
FROM CompanyReturns
WHERE FirstPrice > 0 AND LastPrice IS NOT NULL
ORDER BY Overall_Return_Percent ASC
LIMIT 10;