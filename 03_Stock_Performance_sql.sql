-- Calculate daily price change for each company

SELECT
    Date,
    Company,
    "Opening Price",
    Closing_Price,
    ROUND(Closing_Price - "Opening Price", 2) AS Daily_Change
FROM Stock_prices_cleaned
WHERE Closing_Price IS NOT NULL
  AND "Opening Price" IS NOT NULL
ORDER BY Company, Date
LIMIT 20;

-- Calculate daily percentage return

SELECT
    Date,
    Company,
    "Opening Price",
    Closing_Price,
    ROUND(
        (Closing_Price - "Opening Price")
        / "Opening Price" * 100,
        2
    ) AS Daily_Return_Percent
FROM Stock_prices_cleaned
WHERE Closing_Price IS NOT NULL
  AND "Opening Price" IS NOT NULL
  AND "Opening Price" != 0
ORDER BY Company, Date
LIMIT 20;

-- Calculate average daily return for each company

SELECT
    Company,
    ROUND(
        AVG(
            (Closing_Price - "Opening Price")
            / "Opening Price" * 100
        ), 2
    ) AS Avg_Daily_Return
FROM Stock_prices_cleaned
WHERE Closing_Price IS NOT NULL
  AND "Opening Price" IS NOT NULL
  AND "Opening Price" != 0
GROUP BY Company
ORDER BY Avg_Daily_Return DESC;

-- Calculate average daily trading volume by company

SELECT
    Company,
    ROUND(AVG(Volume), 0) AS Avg_Daily_Volume
FROM Stock_prices_cleaned
WHERE Volume IS NOT NULL
GROUP BY Company
ORDER BY Avg_Daily_Volume DESC;

-- Find highest and lowest recorded prices by company

SELECT
    Company,
    MAX(Highest_Price) AS Highest_Recorded_Price,
    MIN(Lowest_Price) AS Lowest_Recorded_Price
FROM Stock_prices_cleaned
WHERE Highest_Price IS NOT NULL
  AND Lowest_Price IS NOT NULL
GROUP BY Company
ORDER BY Highest_Recorded_Price DESC;

-- Calculate daily return volatility by company

SELECT
    Company,
    ROUND(
        SQRT(
            AVG(Return_Squared) -
            AVG(Daily_Return) * AVG(Daily_Return)
        ),
        4
    ) AS Daily_Volatility
FROM (
    SELECT
        Company,
        (Closing_Price - "Opening Price") / "Opening Price" * 100
            AS Daily_Return,
        ((Closing_Price - "Opening Price") / "Opening Price" * 100) *
        ((Closing_Price - "Opening Price") / "Opening Price" * 100)
            AS Return_Squared
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
      AND "Opening Price" IS NOT NULL
      AND "Opening Price" != 0
)
GROUP BY Company
ORDER BY Daily_Volatility DESC;


SELECT COUNT(*)
FROM Stock_prices_cleaned
WHERE Company LIKE '%Yes Bank%';

SELECT
    Date,
    Company,
    Closing_Price
FROM Stock_prices_cleaned
WHERE Company LIKE '%Yes Bank%'
ORDER BY Date ASC
LIMIT 5;

-- Compare first and last available closing prices

SELECT
    Company,

    (SELECT Closing_Price
     FROM Stock_prices_cleaned AS first_row
     WHERE first_row.Company = main.Company
       AND Closing_Price IS NOT NULL
     ORDER BY Date ASC
     LIMIT 1) AS First_Closing_Price,

    (SELECT Closing_Price
     FROM Stock_prices_cleaned AS last_row
     WHERE last_row.Company = main.Company
       AND Closing_Price IS NOT NULL
     ORDER BY Date DESC
     LIMIT 1) AS Last_Closing_Price

FROM Stock_prices_cleaned AS main
GROUP BY Company;

-- Calculate overall percentage price change

SELECT
    Company,
    First_Closing_Price,
    Last_Closing_Price,
    ROUND(
        (Last_Closing_Price - First_Closing_Price)
        / First_Closing_Price * 100,
        2
    ) AS Overall_Return_Percent
FROM (
    SELECT
        Company,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned AS first_row
         WHERE first_row.Company = main.Company
           AND Closing_Price IS NOT NULL
         ORDER BY Date ASC LIMIT 1) AS First_Closing_Price,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned AS last_row
         WHERE last_row.Company = main.Company
           AND Closing_Price IS NOT NULL
         ORDER BY Date DESC
         LIMIT 1) AS Last_Closing_Price

    FROM Stock_prices_cleaned AS main
    GROUP BY Company
)
WHERE First_Closing_Price != 0
ORDER BY Overall_Return_Percent DESC;

-- Calculate monthly average closing price by company

SELECT
    Company,
    substr(Date, 1, 7) AS Year_Month,
    ROUND(AVG(Closing_Price), 2) AS Monthly_Avg_Price
FROM Stock_prices_cleaned
WHERE Closing_Price IS NOT NULL
GROUP BY Company, Year_Month
ORDER BY Company, Year_Month;

-- Calculate monthly percentage returns

SELECT
    Company,
    Year_Month,
    Monthly_Avg_Price,
    ROUND(
        (
            Monthly_Avg_Price -
            LAG(Monthly_Avg_Price) OVER (
                PARTITION BY Company
                ORDER BY Year_Month
            )
        )
        / LAG(Monthly_Avg_Price) OVER (
            PARTITION BY Company
            ORDER BY Year_Month
        ) * 100,
        2
    ) AS Monthly_Return_Percent
FROM (
    SELECT
        Company,
        substr(Date, 1, 7) AS Year_Month,
        AVG(Closing_Price) AS Monthly_Avg_Price
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
    GROUP BY Company, substr(Date, 1, 7)
);

-- Find the best-performing month for each company

WITH Monthly_Returns AS (
    SELECT
        Company,
        Year_Month,
        Monthly_Return_Percent
    FROM (
        SELECT
            Company,
            Year_Month,
            ROUND(
                (
                    Monthly_Avg_Price -
                    LAG(Monthly_Avg_Price) OVER (
                        PARTITION BY Company
                        ORDER BY Year_Month
                    )
                )
                / LAG(Monthly_Avg_Price) OVER (
                    PARTITION BY Company
                    ORDER BY Year_Month
                ) * 100,
                2
            ) AS Monthly_Return_Percent
        FROM (
            SELECT
                Company,
                substr(Date, 1, 7) AS Year_Month,
                AVG(Closing_Price) AS Monthly_Avg_Price
            FROM Stock_prices_cleaned
            WHERE Closing_Price IS NOT NULL
            GROUP BY Company, substr(Date, 1, 7)
        )
    )
)
SELECT
    Company,
    Year_Month,
    Monthly_Return_Percent
FROM Monthly_Returns
WHERE Monthly_Return_Percent IS NOT NULL
ORDER BY Company, Monthly_Return_Percent DESC;

-- Identify the single best-performing month for each company

WITH Monthly_Returns AS (
    SELECT
        Company,
        Year_Month,
        Monthly_Return_Percent,
        ROW_NUMBER() OVER (
            PARTITION BY Company
            ORDER BY Monthly_Return_Percent DESC
        ) AS Rank_No
    FROM (
        SELECT
            Company,
            Year_Month,
            ROUND(
                (Monthly_Avg_Price - Previous_Month_Price)
                / Previous_Month_Price * 100,
                2
            ) AS Monthly_Return_Percent
        FROM (
            SELECT
                Company,
                Year_Month,
                Monthly_Avg_Price,
                LAG(Monthly_Avg_Price) OVER (
                    PARTITION BY Company
                    ORDER BY Year_Month
                ) AS Previous_Month_Price
            FROM (
                SELECT
                    Company,
                    substr(Date, 1, 7) AS Year_Month,
                    AVG(Closing_Price) AS Monthly_Avg_Price
                FROM Stock_prices_cleaned
                WHERE Closing_Price IS NOT NULL
                GROUP BY Company, substr(Date, 1, 7)
            )
        )
    )
)
SELECT
    Company,
    Year_Month,
    Monthly_Return_Percent
FROM Monthly_Returns
WHERE Rank_No = 1
ORDER BY Monthly_Return_Percent DESC;

-- Identify the single best-performing month for each company

WITH Monthly_Returns AS (
    SELECT
        Company,
        Year_Month,
        Monthly_Return_Percent,
        ROW_NUMBER() OVER (
            PARTITION BY Company
            ORDER BY Monthly_Return_Percent DESC
        ) AS Rank_No
    FROM (
        SELECT
            Company,
            Year_Month,
            ROUND(
                (Monthly_Avg_Price - Previous_Month_Price)
                / Previous_Month_Price * 100,
                2
            ) AS Monthly_Return_Percent
        FROM (
            SELECT
                Company,
                Year_Month,
                Monthly_Avg_Price,
                LAG(Monthly_Avg_Price) OVER (
                    PARTITION BY Company
                    ORDER BY Year_Month
                ) AS Previous_Month_Price
            FROM (
                SELECT
                    Company,
                    substr(Date, 1, 7) AS Year_Month,
                    AVG(Closing_Price) AS Monthly_Avg_Price
                FROM Stock_prices_cleaned
                WHERE Closing_Price IS NOT NULL
                GROUP BY Company, substr(Date, 1, 7)
            )
        )
    )
)
SELECT
    Company,
    Year_Month,
    Monthly_Return_Percent
FROM Monthly_Returns
WHERE Rank_No = 1
ORDER BY Monthly_Return_Percent ASC;

-- Count positive, negative and zero monthly returns

WITH Monthly_Prices AS (
    SELECT
        Company,
        substr(Date, 1, 7) AS Year_Month,
        AVG(Closing_Price) AS Monthly_Avg_Price
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
    GROUP BY Company, substr(Date, 1, 7)
),
Monthly_Returns AS (
    SELECT
        Company,
        (
            Monthly_Avg_Price -
            LAG(Monthly_Avg_Price) OVER (
                PARTITION BY Company
                ORDER BY Year_Month
            )
        ) / LAG(Monthly_Avg_Price) OVER (
            PARTITION BY Company
            ORDER BY Year_Month
        ) * 100 AS Monthly_Return
    FROM Monthly_Prices
)
SELECT
    SUM(CASE WHEN Monthly_Return < 0 THEN 1 ELSE 0 END) AS Negative_Months,
    SUM(CASE WHEN Monthly_Return > 0 THEN 1 ELSE 0 END) AS Positive_Months,
    SUM(CASE WHEN Monthly_Return = 0 THEN 1 ELSE 0 END) AS Zero_Months
FROM Monthly_Returns;

-- Best and worst monthly returns by company

WITH Monthly_Prices AS (
    SELECT
        Company,
        substr(Date, 1, 7) AS Year_Month,
        AVG(Closing_Price) AS Monthly_Avg_Price
    FROM Stock_prices_cleaned
    WHERE Closing_Price IS NOT NULL
    GROUP BY Company, substr(Date, 1, 7)
),
Monthly_Returns AS (
    SELECT
        Company,
        Year_Month,
        ROUND(
            (Monthly_Avg_Price -
             LAG(Monthly_Avg_Price) OVER (
                 PARTITION BY Company ORDER BY Year_Month
             ))
            / LAG(Monthly_Avg_Price) OVER (
                 PARTITION BY Company ORDER BY Year_Month
             ) * 100,
            2
        ) AS Monthly_Return
    FROM Monthly_Prices
)
SELECT
    Company,
    MAX(Monthly_Return) AS Best_Monthly_Return,
    MIN(Monthly_Return) AS Worst_Monthly_Return
FROM Monthly_Returns
WHERE Monthly_Return IS NOT NULL
GROUP BY Company
ORDER BY Best_Monthly_Return DESC;

