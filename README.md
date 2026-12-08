# Retail & E-Commerce Returns and Profitability Analysis

An end-to-end data analytics project: SQL Server for cleaning and joins, Python for RFM customer segmentation, and a 3-page Power BI dashboard.

Business question: Where does the business lose money through returns and heavy discounts, and which customers are worth keeping?

## Tools

- SQL Server (SSMS): import, join, clean, validate
- Python (pandas, Google Colab): RFM segmentation and churn flag
- Power BI Desktop: 3-page interactive dashboard

## Dataset

Superstore Sales sample dataset (Tableau sample data), three sheets:

- Orders: 10,194 order lines (customers, dates, region, category, sales, discount, profit)
- Returns: 296 returned orders
- People: regional managers

This is a sample dataset used to practise a real analyst workflow, not a real company's data.

## Workflow

1. Load the three sheets as raw tables in SQL Server. Raw tables are never edited.
2. Combine with LEFT JOINs (Orders + Returns on Order ID, Orders + People on Region) and convert data types safely with TRY_CAST and TRY_CONVERT.
3. Validate: missing customers, zero or negative quantity, missing product names, and exact duplicates. 2 duplicate rows were removed with ROW_NUMBER, leaving 10,192 rows.
4. Add analysis columns: return flag, order year, delivery days, profit margin.
5. Segment customers in Python: Recency, Frequency, Monetary scores (1 to 5), six segments, and a churn flag (no order in 180+ days).
6. Build the dashboard in Power BI with DAX measures.

## Dashboard

1. Home: navigation and key metrics glossary
2. Business Overview: sales, profit, margin, return rate, profit by sub-category, region, and year
3. RFM Analysis: segment table, average customer value, customers per segment, return rate by segment



![Home](screenshots/home.png)

![Business Overview](screenshots/Business%20Overview.png)

![RFM Analysis](screenshots/RFM%20Analysis.png)













## Key findings
- Heavy discounts lose money. Order lines with a discount above 20% (about 14% of lines) lost roughly $136K, and 97% of them were unprofitable.
- Furniture has a 2.6% margin versus about 17% for Office Supplies and Technology. Tables (about -$17.8K) and Bookcases (about -$3.6K) lose money.
- 5.8% of orders were returned, covering about $180K of sales. Technology (7.9%) and Furniture (7.5%) have the highest return rates.
- Central region has the lowest margin (7.9%) versus West (15.0%).
- Champions are about 13% of customers but about 25% of sales, with the lowest return rate (4.4%).
- At Risk customers have the highest margin (16.1%), but about 49% have already churned.

## Recommendations

1. Cap discounts at 20% and require approval above it, starting with Furniture.
2. Reprice or limit discounts on Tables and Bookcases.
3. Reduce returns in Technology and Furniture and start tracking return reasons.
4. Run a win-back campaign for At Risk customers using perks or free shipping instead of deep discounts.
5. Protect Champions with loyalty benefits.
6. Investigate discounting and costs in the Central region.

## Limitations

- Sample data, not a real company's.
- No return reasons in the data.
- Churn is defined as no order in 180+ days, an analyst choice rather than a company rule.
- The return flag applies to a whole order, and profit is not adjusted for refunds.

## Repository structure

sql/          SQL script (load checks, join, clean, dedupe, export)
notebooks/    Python RFM notebook (Google Colab)
dashboard/    Power BI file (.pbix) and PDF export
screenshots/  Dashboard page screenshots
data/         Cleaned data used for the dashboard



Manasa J Y

