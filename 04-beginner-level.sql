--1. Total Sales by Region + Grand Total
--Using ROLLUP , calculate total sales for each region .
--Your result should contain:
--Region TotalSales
------------- ----------
--  North ...
--  South ...
--  East ...
--  West ...
--  NULL Grand Total
--Requirement: Use ROLLUP .

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        ELSE r.region
    END AS Region,
    SUM(s.amount) AS TotalSales
FROM Sales s
    JOIN Regions r ON s.region_id = r.region_id
GROUP BY
    ROLLUP (r.Region);

-- 2. Sales by Region and Category
-- Using ROLLUP , calculate total sales for each:
--     Region
--     └── Category
-- Your result should show:
--     Sales for each region/category combination
--     Regional subtotal
--     Grand total
-- Example structure:
--     North Electronics ...
--     North Furniture ...
--     North NULL ← North subtotal
--     South Electronics ...
--     South Furniture ...
--     South NULL ← South subtotal
--     NULL NULL ← Grand total

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        ELSE r.region
    END AS Region,
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        WHEN GROUPING(c.category) = 1 THEN r.region + ' Sub Total'
        ELSE c.category
    END AS Category,
    SUM(s.amount) AS TotalSales
FROM
    Sales AS s
    JOIN Regions AS r ON s.region_id = r.region_id
    JOIN Products AS p ON s.product_id = p.product_id
    JOIN Categories AS c ON p.category_id = c.category_id
GROUP BY
    ROLLUP (r.region, c.category);

-- 3. Quantity Sold by Category
-- Using ROLLUP , calculate:
--     Total quantity for each category
--     Grand total quantity
-- Use:
--     SUM(quantity)

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(c.category) = 1 THEN 'Grand Total'
        ELSE c.category
    END AS Category,
    SUM(s.quantity) AS QuantitiesSold
FROM
    Sales AS s
    JOIN Products AS p ON s.product_id = p.product_id
    JOIN Categories AS c ON p.category_id = c.category_id
GROUP BY
    ROLLUP (c.category);

-- 4. Sales by Salesperson and Region
-- Using ROLLUP, calculate total sales grouped by:
--	Salesperson
--	Region
-- You should get:
--	Salesperson Region Sales
--	----------- ---------- -----
--	Ali North ...
--	Ali South ...
--	Ali NULL ← Ali subtotal
--	Ahmed North ...
--	Ahmed South ...
--	Ahmed NULL ← Ahmed subtotal
--	NULL NULL ← Grand total

-- 4. Sales by Salesperson and Region

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(sp.salesperson) = 1 THEN 'Grand Total'
        ELSE sp.salesperson
    END AS SalesPerson,
    CASE
        WHEN GROUPING(sp.salesperson) = 1 THEN 'Grand Total'
        WHEN GROUPING(r.region) = 1 THEN sp.salesperson + ' Sub Total'
        ELSE r.region
    END AS Region,
    SUM(s.amount) AS TotalSales
FROM
    Sales AS s
    JOIN Regions AS r ON s.region_id = r.region_id
    JOIN Salespeople AS sp ON s.salesperson_id = sp.salesperson_id
GROUP BY
    ROLLUP (sp.salesperson, r.region);

-- 5. Average Sale Amount by Region
-- Using ROLLUP , calculate:
--     Average sale amount per region
--     Overall average sale amount
-- Use:
--     AVG(amount)

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Overall Average'
        ELSE r.region
    END AS region,
    CAST(
        AVG(s.amount) AS DECIMAL(12, 2)
    ) AS average_sale_amount
FROM Regions r
    JOIN Sales s ON r.region_id = s.region_id
GROUP BY
    ROLLUP (r.region);

-- 6. Number of Sales by Category
-- Using ROLLUP , calculate:
--     Number of sales per category
--     Total number of sales
-- Use:
--     COUNT(*)

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(c.category) = 1 THEN 'All Categories'
        ELSE c.category
    END AS category,
    COUNT(*) AS no_of_sales
FROM
    Sales s
    JOIN Products p ON s.product_id = p.product_id
    JOIN Categories c ON p.category_id = c.category_id
GROUP BY
    ROLLUP (c.category);

-- 7. Sales by Region → City
-- Using ROLLUP , calculate sales at three levels:
--     Region + City
--     Region
--     Grand Total
-- For example:
--     North Lahore 500000
--     North Islamabad 300000
--     North NULL 800000
--     South Karachi 900000
--     South Hyderabad 200000
--     South NULL 1100000
--     NULL NULL 1900000

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        ELSE r.region
    END AS region,
    CASE
        WHEN GROUPING(r.region) = 1 THEN NULL
        WHEN GROUPING(r.city) = 1 THEN 'Region Total'
        ELSE r.city
    END AS city,
    CAST(
        SUM(s.amount) AS DECIMAL(12, 2)
    ) AS total_sale_amount
FROM Regions r
    JOIN Sales s ON r.region_id = s.region_id
GROUP BY
    ROLLUP (r.region, r.city);