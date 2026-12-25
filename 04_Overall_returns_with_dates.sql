-- Overall percentage price change with first and last dates

SELECT
    Company,
    First_Date,
    First_Closing_Price,
    Last_Date,
    Last_Closing_Price,
    ROUND(
        (Last_Closing_Price - First_Closing_Price)
        / First_Closing_Price * 100,
        2
    ) AS Overall_Return_Percent
FROM (
    SELECT
        Company,

        (SELECT Date
         FROM Stock_prices_cleaned AS first_row
         WHERE first_row.Company = main.Company
           AND Closing_Price IS NOT NULL
         ORDER BY Date ASC LIMIT 1) AS First_Date,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned AS first_row
         WHERE first_row.Company = main.Company
           AND Closing_Price IS NOT NULL
         ORDER BY Date ASC LIMIT 1) AS First_Closing_Price,

        (SELECT Date
         FROM Stock_prices_cleaned AS last_row
         WHERE last_row.Company = main.Company
           AND Closing_Price IS NOT NULL
         ORDER BY Date DESC LIMIT 1) AS Last_Date,

        (SELECT Closing_Price
         FROM Stock_prices_cleaned AS last_row
         WHERE last_row.Company = main.Company
           AND Closing_Price IS NOT NULL
         ORDER BY Date DESC LIMIT 1) AS Last_Closing_Price

    FROM Stock_prices_cleaned AS main
    GROUP BY Company
)
WHERE First_Closing_Price != 0
ORDER BY Overall_Return_Percent DESC;