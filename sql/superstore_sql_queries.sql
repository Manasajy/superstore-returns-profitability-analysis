-- Retail & E-Commerce Returns and Profitability Analysis
-- SQL Server script: validate, combine, clean, deduplicate, export
-- Raw tables loaded from CSV: orders, returns, people (never edited)

USE EcommerceCustomerAnalytics;

-- 1. Check the load
SELECT COUNT(*) AS total_orders FROM orders;      -- expect 10194
SELECT COUNT(*) AS total_returns FROM returns;    -- expect 296
SELECT COUNT(*) AS total_people FROM people;      -- expect 4

-- 2. Combine the three tables with safe type conversion
DROP TABLE IF EXISTS orders_combined;

SELECT
  TRY_CAST(o.Row_ID AS INT)             AS Row_ID,
  o.Order_ID,
  TRY_CONVERT(date, o.Order_Date)       AS Order_Date,
  TRY_CONVERT(date, o.Ship_Date)        AS Ship_Date,
  o.Ship_Mode,
  o.Customer_ID,
  o.Customer_Name,
  o.Segment,
  o.Country_Region,
  o.City,
  o.State_Province,
  o.Postal_Code,
  o.Region,
  COALESCE(p.Regional_Manager, 'Unknown') AS Regional_Manager,
  o.Product_ID,
  o.Category,
  o.Sub_Category,
  o.Product_Name,
  TRY_CAST(o.Sales AS DECIMAL(12,4))    AS Sales,
  TRY_CAST(o.Quantity AS SMALLINT)      AS Quantity,
  TRY_CAST(o.Discount AS DECIMAL(4,2))  AS Discount,
  TRY_CAST(o.Profit AS DECIMAL(12,4))   AS Profit,
  COALESCE(r.Returned, 'No')            AS Returned
INTO orders_combined
FROM orders o
LEFT JOIN returns r ON o.Order_ID = r.Order_ID
LEFT JOIN people  p ON o.Region   = p.Region;

-- 3. Check column types and failed conversions
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'orders_combined';

SELECT COUNT(*) AS total_rows FROM orders_combined;
SELECT COUNT(*) AS failed_rows FROM orders_combined WHERE Order_Date IS NULL;
SELECT COUNT(*) AS failed_rows FROM orders_combined WHERE Sales IS NULL;
SELECT COUNT(*) AS failed_rows FROM orders_combined WHERE Profit IS NULL;
SELECT COUNT(*) AS returned_rows FROM orders_combined WHERE Returned = 'Yes';

-- 4. Data quality checks
-- 4a. Missing customer
SELECT COUNT(*) AS missing_customer
FROM orders_combined
WHERE Customer_ID IS NULL OR LTRIM(RTRIM(Customer_ID)) = '';

-- 4b. Zero or negative quantity
SELECT COUNT(*) AS bad_quantity
FROM orders_combined
WHERE Quantity <= 0;

-- 4c. Missing product name
SELECT COUNT(*) AS missing_product_name
FROM orders_combined
WHERE Product_Name IS NULL OR LTRIM(RTRIM(Product_Name)) = '';

-- 4d. Exact duplicate rows (Row_ID excluded because it is unique per row)
SELECT Order_ID, Product_ID, Customer_ID, Order_Date, Sales, Quantity, Discount, Profit,
       COUNT(*) AS times
FROM orders_combined
GROUP BY Order_ID, Product_ID, Customer_ID, Order_Date, Sales, Quantity, Discount, Profit
HAVING COUNT(*) > 1;

-- 5. Remove duplicates and create the final clean table
DROP TABLE IF EXISTS orders_final;

WITH ranked AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY Order_ID, Product_ID, Customer_ID, Order_Date, Sales, Quantity, Discount, Profit
           ORDER BY Row_ID
         ) AS rn
  FROM orders_combined
)
SELECT *
INTO orders_final
FROM ranked
WHERE rn = 1;

ALTER TABLE orders_final DROP COLUMN rn;

SELECT COUNT(*) AS final_rows FROM orders_final;   -- expect 10192

-- 6. Add analysis columns and create the export table
DROP TABLE IF EXISTS orders_export;

SELECT *,
  CASE WHEN Returned = 'Yes' THEN 1 ELSE 0 END  AS Is_Returned,
  YEAR(Order_Date)                              AS Order_Year,
  DATEDIFF(day, Order_Date, Ship_Date)          AS Delivery_Days,
  Profit / Sales                                AS Profit_Margin
INTO orders_export
FROM orders_final;

SELECT COUNT(*) AS total_rows FROM orders_export;  -- expect 10192

-- orders_export is saved as orders_export.csv and used for RFM segmentation in Python

