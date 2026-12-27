WITH CompanyReturns AS (
    SELECT
        Company,
        (
            MAX(CASE WHEN Date = FirstDate THEN Closing_Price END)
            - MAX(CASE WHEN Date = FirstDate THEN Closing_Price END)
        ) AS Placeholder
    FROM Stock_prices_cleaned
    GROUP BY Company
),
PriceDates AS (
    SELECT
        Company,
        MIN(CASE WHEN Closing_Price IS NOT NULL THEN Date END) AS FirstDate,
        MAX(CASE WHEN Closing_Price IS NOT NULL THEN Date END) AS LastDate
    FROM Stock_prices_cleaned
    GROUP BY Company
),
Returns AS (
    SELECT
        p.Company,
        (
            (
                SELECT Closing_Price
                FROM Stock_prices_cleaned s
                WHERE s.Company = p.Company
                  AND s.Date = p.LastDate
                  AND s.Closing_Price IS NOT NULL
                LIMIT 1
            )
            -
            (
                SELECT Closing_Price
                FROM Stock_prices_cleaned s
                WHERE s.Company = p.Company
                  AND s.Date = p.FirstDate
                  AND s.Closing_Price IS NOT NULL
                LIMIT 1
            )
        )
        /
        (
            SELECT Closing_Price
            FROM Stock_prices_cleaned s
            WHERE s.Company = p.Company
              AND s.Date = p.FirstDate
              AND s.Closing_Price IS NOT NULL
            LIMIT 1
        ) * 100 AS Overall_Return
    FROM PriceDates p
),
RankedReturns AS (
    SELECT
        Overall_Return,
        ROW_NUMBER() OVER (ORDER BY Overall_Return) AS RowNum,
        COUNT(*) OVER () AS TotalCompanies
    FROM Returns
    WHERE Overall_Return IS NOT NULL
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
    ROUND((SELECT Median_Return FROM MedianReturn), 2) AS Median_Return_Percent,
    SUM(CASE WHEN Overall_Return > 0 THEN 1 ELSE 0 END) AS Positive_Companies,
    SUM(CASE WHEN Overall_Return < 0 THEN 1 ELSE 0 END) AS Negative_Companies,
    SUM(CASE WHEN Overall_Return = 0 THEN 1 ELSE 0 END) AS Unchanged_Companies
FROM Returns;