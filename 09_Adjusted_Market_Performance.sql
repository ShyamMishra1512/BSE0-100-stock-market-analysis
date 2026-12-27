WITH PriceDates AS (
    SELECT
        Company,
        MIN(CASE WHEN Closing_Price IS NOT NULL THEN Date END) AS FirstDate,
        MAX(CASE WHEN Closing_Price IS NOT NULL THEN Date END) AS LastDate
    FROM Stock_prices_cleaned
    GROUP BY Company
),

CompanyPrices AS (
    SELECT
        p.Company,
        (SELECT Closing_Price
         FROM Stock_prices_cleaned s
         WHERE s.Company = p.Company
           AND s.Date = p.FirstDate
         LIMIT 1) AS FirstPrice,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned s
         WHERE s.Company = p.Company
           AND s.Date = p.LastDate
         LIMIT 1) AS LastPrice

    FROM PriceDates p
),

AdjustedReturns AS (

    -- Ordinary company returns, excluding the three replaced entries
    SELECT
        Company,
        (LastPrice - FirstPrice) * 100.0 / FirstPrice AS Overall_Return
    FROM CompanyPrices
    WHERE Company NOT IN (
        'Tata Motors Limited',
        'Tata Motors Passenger Vehicles Ltd',
        'ITC Limited'
    )
    AND FirstPrice > 0
    AND LastPrice IS NOT NULL

    UNION ALL

    -- Tata Motors: combine PV and CV ending values
    SELECT
        'Tata Motors (Adjusted)',
        (pv.LastPrice + cv.LastPrice - pv.FirstPrice)
        * 100.0 / pv.FirstPrice
    FROM CompanyPrices pv
    JOIN CompanyPrices cv
      ON cv.Company = 'Tata Motors Limited'
    WHERE pv.Company = 'Tata Motors Passenger Vehicles Ltd'

    UNION ALL

    -- ITC: include 0.1 ITC Hotels share per ITC share
    SELECT
        'ITC (Adjusted)',
        (itc.LastPrice + (167.25 * 0.1) - itc.FirstPrice)
        * 100.0 / itc.FirstPrice
    FROM CompanyPrices itc
    WHERE itc.Company = 'ITC Limited'
),

RankedReturns AS (
    SELECT
        Overall_Return,
        ROW_NUMBER() OVER (ORDER BY Overall_Return) AS RowNum,
        COUNT(*) OVER () AS TotalCompanies
    FROM AdjustedReturns
),

MedianReturn AS (
    SELECT AVG(Overall_Return) AS Median_Return
    FROM RankedReturns
    WHERE RowNum IN (
        (TotalCompanies + 1) / 2,
        (TotalCompanies + 2) / 2
    )
)

SELECT
    COUNT(*) AS Total_Companies,
    ROUND(AVG(Overall_Return), 2) AS Average_Return_Percent,
    ROUND((SELECT Median_Return FROM MedianReturn), 2)
        AS Median_Return_Percent,
    SUM(CASE WHEN Overall_Return > 0 THEN 1 ELSE 0 END)
        AS Positive_Companies,
    SUM(CASE WHEN Overall_Return < 0 THEN 1 ELSE 0 END)
        AS Negative_Companies,
    SUM(CASE WHEN Overall_Return = 0 THEN 1 ELSE 0 END)
        AS Unchanged_Companies
FROM AdjustedReturns;