
-- BSE 100 Sector Performance Analysis
-- Period: October 2024 to October 2026
-- Measures: Average Return, Median Return and Return Dispersion

-- =====================================================
-- 1. AVERAGE SECTOR RETURNS
-- =====================================================

WITH Ranked_Prices AS (
    SELECT
        Company,
        Date,
        Closing_Price,
        ROW_NUMBER() OVER (
            PARTITION BY Company ORDER BY Date ASC
        ) AS First_Row,
        ROW_NUMBER() OVER (
            PARTITION BY Company ORDER BY Date DESC
        ) AS Last_Row
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
),
Company_Returns AS (
    SELECT
        Company,
        (
            MAX(CASE WHEN Last_Row = 1 THEN Closing_Price END)
            -
            MAX(CASE WHEN First_Row = 1 THEN Closing_Price END)
        )
        / MAX(CASE WHEN First_Row = 1 THEN Closing_Price END) * 100
        AS Overall_Return_Percent
    FROM Ranked_Prices
    GROUP BY Company
)
SELECT
    M.Sector,
    COUNT(*) AS Number_of_Companies,
    ROUND(AVG(R.Overall_Return_Percent), 2) AS Average_Return_Percent,
    SUM(CASE WHEN R.Overall_Return_Percent > 0 THEN 1 ELSE 0 END) AS Positive_Companies,
    SUM(CASE WHEN R.Overall_Return_Percent < 0 THEN 1 ELSE 0 END) AS Negative_Companies
FROM Company_Returns R
JOIN Company_Sector_Mapping M
    ON R.Company = M.Company
GROUP BY M.Sector
ORDER BY Average_Return_Percent DESC;


-- =====================================================
-- 2. MEDIAN SECTOR RETURNS
-- =====================================================

WITH Ranked_Prices AS (
    SELECT
        Company,
        Date,
        Closing_Price,
        ROW_NUMBER() OVER (
            PARTITION BY Company ORDER BY Date ASC
        ) AS First_Row,
        ROW_NUMBER() OVER (
            PARTITION BY Company ORDER BY Date DESC
        ) AS Last_Row
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
),
Company_Returns AS (
    SELECT
        Company,
        (
            MAX(CASE WHEN Last_Row = 1 THEN Closing_Price END)
            -
            MAX(CASE WHEN First_Row = 1 THEN Closing_Price END)
        )
        / MAX(CASE WHEN First_Row = 1 THEN Closing_Price END) * 100
        AS Overall_Return_Percent
    FROM Ranked_Prices
    GROUP BY Company
),
Sector_Ranked AS (
    SELECT
        M.Sector,
        R.Overall_Return_Percent,
        ROW_NUMBER() OVER (
            PARTITION BY M.Sector
            ORDER BY R.Overall_Return_Percent
        ) AS Row_Num,
        COUNT(*) OVER (
            PARTITION BY M.Sector
        ) AS Sector_Count
    FROM Company_Returns R
    JOIN Company_Sector_Mapping M
        ON R.Company = M.Company
)
SELECT
    Sector,
    MAX(Sector_Count) AS Number_of_Companies,
    ROUND(AVG(
        CASE
            WHEN Row_Num IN (
                (Sector_Count + 1) / 2,
                (Sector_Count + 2) / 2
            )
            THEN Overall_Return_Percent
        END
    ), 2) AS Median_Return_Percent
FROM Sector_Ranked
GROUP BY Sector
ORDER BY Median_Return_Percent DESC;


-- =====================================================
-- 3. SECTOR RETURN DISPERSION
-- Population standard deviation of company-level returns
-- =====================================================

WITH Ranked_Prices AS (
    SELECT
        Company,
        Date,
        Closing_Price,
        ROW_NUMBER() OVER (
            PARTITION BY Company ORDER BY Date ASC
        ) AS First_Row,
        ROW_NUMBER() OVER (
            PARTITION BY Company ORDER BY Date DESC
        ) AS Last_Row
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
),
Company_Returns AS (
    SELECT
        Company,
        (
            MAX(CASE WHEN Last_Row = 1 THEN Closing_Price END)
            -
            MAX(CASE WHEN First_Row = 1 THEN Closing_Price END)
        )
        / MAX(CASE WHEN First_Row = 1 THEN Closing_Price END) * 100
        AS Overall_Return_Percent
    FROM Ranked_Prices
    GROUP BY Company
),
Sector_Returns AS (
    SELECT
        M.Sector,
        R.Overall_Return_Percent
    FROM Company_Returns R
    JOIN Company_Sector_Mapping M
        ON R.Company = M.Company
)
SELECT
    Sector,
    COUNT(*) AS Number_of_Companies,
    ROUND(AVG(Overall_Return_Percent), 2) AS Average_Return,
    ROUND(
        SQRT(
            AVG(Overall_Return_Percent * Overall_Return_Percent)
            -
            AVG(Overall_Return_Percent) * AVG(Overall_Return_Percent)
        ), 2
    ) AS Return_Standard_Deviation
FROM Sector_Returns
GROUP BY Sector
ORDER BY Return_Standard_Deviation DESC;
