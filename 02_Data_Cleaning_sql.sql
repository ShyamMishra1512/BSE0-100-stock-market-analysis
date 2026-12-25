CREATE TABLE Stock_prices_cleaned AS
SELECT
    printf(
        '%04d-%02d-%02d',
        CAST(substr(Date, instr(Date, '/') + instr(substr(Date, instr(Date, '/') + 1), '/') + 1) AS INTEGER),
        CAST(substr(Date, 1, instr(Date, '/') - 1) AS INTEGER),
        CAST(substr(
            Date,
            instr(Date, '/') + 1,
            instr(substr(Date, instr(Date, '/') + 1), '/') - 1
        ) AS INTEGER)
    ) AS Date,
    Company,
    "Opening Price",
    Highest_Price,
    Lowest_Price,
    Closing_Price,
    Volume
FROM Stock_prices;

