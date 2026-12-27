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
           AND s.Closing_Price IS NOT NULL
         LIMIT 1) AS FirstPrice,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned s
         WHERE s.Company = p.Company
           AND s.Date = p.LastDate
           AND s.Closing_Price IS NOT NULL
         LIMIT 1) AS LastPrice

    FROM PriceDates p
),

AdjustedReturns AS (

    SELECT
        Company,
        (LastPrice - FirstPrice) * 100.0 / FirstPrice AS Adjusted_Return
    FROM CompanyPrices
    WHERE Company NOT IN (
        'Tata Motors Limited',
        'Tata Motors Passenger Vehicles Ltd',
        'ITC Limited'
    )
    AND FirstPrice > 0
    AND LastPrice IS NOT NULL

    UNION ALL

    SELECT
        'Tata Motors (Adjusted)',
        (pv.LastPrice + cv.LastPrice - pv.FirstPrice)
        * 100.0 / pv.FirstPrice
    FROM CompanyPrices pv
    JOIN CompanyPrices cv
      ON cv.Company = 'Tata Motors Limited'
    WHERE pv.Company = 'Tata Motors Passenger Vehicles Ltd'

    UNION ALL

    SELECT
        'ITC (Adjusted)',
        (itc.LastPrice + (167.25 * 0.1) - itc.FirstPrice)
        * 100.0 / itc.FirstPrice
    FROM CompanyPrices itc
    WHERE itc.Company = 'ITC Limited'
)

SELECT
    Company,
    ROUND(Adjusted_Return, 2) AS Adjusted_Return_Percent
FROM AdjustedReturns
ORDER BY Adjusted_Return DESC
LIMIT 10;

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
           AND s.Closing_Price IS NOT NULL
         LIMIT 1) AS FirstPrice,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned s
         WHERE s.Company = p.Company
           AND s.Date = p.LastDate
           AND s.Closing_Price IS NOT NULL
         LIMIT 1) AS LastPrice

    FROM PriceDates p
),

AdjustedReturns AS (
    SELECT
        Company,
        (LastPrice - FirstPrice) * 100.0 / FirstPrice AS Adjusted_Return
    FROM CompanyPrices
    WHERE Company NOT IN (
        'Tata Motors Limited',
        'Tata Motors Passenger Vehicles Ltd',
        'ITC Limited'
    )
    AND FirstPrice > 0
    AND LastPrice IS NOT NULL

    UNION ALL

    SELECT
        'Tata Motors (Adjusted)',
        (pv.LastPrice + cv.LastPrice - pv.FirstPrice)
        * 100.0 / pv.FirstPrice
    FROM CompanyPrices pv
    JOIN CompanyPrices cv
      ON cv.Company = 'Tata Motors Limited'
    WHERE pv.Company = 'Tata Motors Passenger Vehicles Ltd'

    UNION ALL

    SELECT
        'ITC (Adjusted)',
        (itc.LastPrice + (167.25 * 0.1) - itc.FirstPrice)
        * 100.0 / itc.FirstPrice
    FROM CompanyPrices itc
    WHERE itc.Company = 'ITC Limited'
)

SELECT
    Company,
    ROUND(Adjusted_Return, 2) AS Adjusted_Return_Percent
FROM AdjustedReturns
ORDER BY Adjusted_Return ASC
LIMIT 10;