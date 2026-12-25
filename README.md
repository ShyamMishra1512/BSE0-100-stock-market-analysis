# BSE 100 Stock Market Analysis

An independent financial analytics project analysing historical stock market data for 100 BSE-listed companies using SQL and Power BI.

## Project Overview

- **Companies:** 100
- **Records:** 52,200 daily stock records
- **Period:** October 2024 – October 2026
- **Database:** SQLite
- **Tools:** Excel, DB Browser for SQLite, SQL, Power BI and DAX

## Project Workflow

### 1. Data Validation and Cleaning
- Validated the dataset and checked record counts.
- Identified missing values and duplicate records.
- Created a cleaned dataset while preserving the original table.

### 2. SQL Analysis
Used SQL to analyse:
- Daily stock price movements and percentage returns.
- Monthly price performance and returns.
- Trading volume and price volatility.
- Overall stock performance.
- Top and bottom-performing companies.

### 3. Power BI Dashboard
![BSE 100 Power BI Dashboard](BSE_dashboard.png)
Developed an interactive dashboard featuring:
- Key dataset metrics.
- Daily and yearly closing price trends.
- Top 10 and bottom 10 performing companies.
- Company-level performance comparisons.
- Interactive company filtering.

## Repository Structure

- `01_Data_Validation.sql` – Data quality checks.
- `02_Data_Cleaning.sql` – Data cleaning process.
- `03_Stock_Performance.sql` – Stock performance analysis.

## Key Calculation

Overall price return was calculated as:

`((Last Closing Price - First Closing Price) / First Closing Price) * 100`

*Returns represent price changes over the dataset period and do not include dividends.*

## Project Objective

To apply SQL-based data analysis and Power BI visualisation techniques to historical equity market data and develop practical financial analytics skills.

## Key Findings

Based on the overall price-change analysis:

**Top Performing Companies**
- One 97 Communications Ltd. – +115.44%
- TVS Motor Company – +68.44%
- Federal Bank – +67.88%
- Divi's Laboratories – +64.83%
- Adani Power – +59.74%

**Lowest Performing Companies**
- Tata Motors Passenger Vehicles Ltd. – -68.21%
- Suzlon Energy – -49.45%
- ITC – -45.63%
- REC – -45.48%
- PB Fintech – -41.05%

**Methodology:** Overall price change was calculated using each company's first and last available closing prices in the dataset.

*Note: These are observed price changes, not dividend-adjusted total returns. Corporate-action adjustments have not yet been independently verified.*

## Disclaimer

This project is for educational and analytical purposes only. It does not constitute investment advice.
