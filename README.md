# BSE 100 Stock Market Analysis

An independent financial analytics project analysing historical stock market data for 100 BSE-listed companies using SQL, SQLite, Excel and Power BI.

## Project Overview

- **Companies:** 100
- **Records:** 52,200 daily stock records
- **Study Period:** 31 October 2024 – 30 October 2026
- **Database:** SQLite
- **Tools:** Excel, DB Browser for SQLite, SQL, Power BI and DAX

## Project Workflow

### 1. Data Validation and Cleaning
- Validated dataset structure, record counts and company coverage.
- Identified missing values and checked for duplicate records.
- Created a cleaned dataset while preserving the original data.

### 2. SQL Analysis

Used SQL to investigate:

- Daily stock price movements and percentage returns.
- Monthly and overall stock performance.
- Trading volume and price movements.
- Company-level performance comparisons.
- Top and bottom-performing companies.
- Sector-level performance and return dispersion.
- Corporate-action adjustments for selected demergers.
- Overall market performance before and after these adjustments.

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
- `04_Overall_Returns_With_Dates.sql` – Company-level returns and date comparisons.
- `05_Sector_Performance_Analysis.sql` – Sector-level analysis.
- `06_Overall_Market_Analysis.sql` – Overall market statistics.
- `07_Top_Bottom_Companies.sql` – Original top and bottom performers.
- `08_Corporate_Action_Adjustments.sql` – Selected demerger adjustments.
- `09_Adjusted_Market_Performance.sql` – Adjusted market-level statistics.
- `10_Adjusted_Top_Bottom_Rankings.sql` – Adjusted company rankings.

## Methodology

### Return Calculation

Overall price return was calculated using each company's first and last available closing prices:

`((Last Closing Price - First Closing Price) / First Closing Price) × 100`

The analysis uses price returns and excludes cash dividends and dividend reinvestment. Therefore, the results represent changes in stock prices rather than total shareholder returns.

### Sector Analysis

Sector returns represent equally weighted averages of the constituent companies' individual price returns. They are not market-cap-weighted sector index returns.

Sector classifications were created for this project to facilitate comparisons and should not be interpreted as official BSE sector classifications.

### Corporate Actions

Selected adjustments were made to account for the demergers of Tata Motors and ITC, incorporating the value of shares distributed to existing shareholders.

The adjusted market analysis combines the two Tata Motors entities into one shareholder-level group, resulting in 99 company groups.

Additional corporate-action checks were conducted for identified bonus issues and stock splits involving companies such as HDFC Bank, Bajaj Finance, Nestlé India, Adani Power, Ashok Leyland, Pidilite Industries, Wipro, Kotak Mahindra Bank and Shriram Finance.

Historical price patterns around these events suggest that the dataset already reflects the relevant adjustments. No additional adjustments were applied to avoid double-counting.

TVS Motor's redeemable preference-share distribution was identified but not incorporated into the equity price-return calculation.

## Key Findings

### Original Price-Return Analysis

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

### Adjusted Market Analysis

After incorporating the selected demerger adjustments:

- Suzlon Energy Ltd. – −49.45%
- REC Limited – −45.48%
- ITC (Adjusted) – −42.21%
- PB Fintech Limited – −41.05%
- Havells India Limited – −38.21%
- Tata Consultancy Services Limited – −37.15%
- Jio Financial Services Limited – −36.56%
- Trent Limited – −36.50%
- Godrej Consumer Products Limited – −36.49%
- Varun Beverages Ltd. – −33.95%

- **Company groups analysed:** 99
- **Average price return:** +2.15%
- **Median price return:** +2.03%
- **Positive groups:** 50
- **Negative groups:** 49

The adjusted bottom 10 ranking places Suzlon Energy at the lowest position, while Tata Motors moves out of the bottom 10 following its demerger adjustment.

## Limitations

- Dividends and dividend reinvestment are excluded.
- Corporate-action adjustments are selective and limited to the Tata Motors and ITC demergers in this analysis.
- Other corporate actions, including stock splits and bonus issues, have not been comprehensively adjusted or independently verified across all companies.
- Sector averages are equally weighted and do not represent official sector index performance.
- The results are historical observations and should not be interpreted as predictions of future performance.

## Project Objective

To apply SQL-based financial data analysis and Power BI visualisation techniques to historical equity market data, investigate company and sector performance, and develop practical financial analytics skills.

## Disclaimer

This project is for educational and analytical purposes only. It does not constitute investment advice.
