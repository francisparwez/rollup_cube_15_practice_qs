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

-- 8. Compare ROLLUP with Normal GROUP BY
-- Write two queries.
-- Query A
-- Use:
-- GROUP BY region, category
-- Query B
-- Use:
-- GROUP BY ROLLUP(region, category)
-- Compare the results.
-- Answer:
-- 1. What additional rows does ROLLUP produce?
-- 2. What does the NULL in category represent?
-- 3. What does the final NULL, NULL row represent?

USE SalesAnalyticsDB;
GO

SELECT r.region, c.category, SUM(s.amount) AS total_sales
FROM
    Sales s
    JOIN Products p ON s.product_id = p.product_id
    JOIN Categories c ON p.category_id = c.category_id
    JOIN Regions r ON s.region_id = r.region_id
GROUP BY
    r.region,
    c.category;

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        ELSE r.region
    END AS region,
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        WHEN GROUPING(c.category) = 1 THEN 'Category Total'
        ELSE c.category
    END AS category,
    SUM(s.amount) AS total_sales
FROM
    Sales s
    JOIN Products p ON s.product_id = p.product_id
    JOIN Categories c ON p.category_id = c.category_id
    JOIN Regions r ON s.region_id = r.region_id
GROUP BY
    ROLLUP (r.region, c.category);

-- 1. What additional rows does ROLLUP produce?
-- ROLLUP produces two additional types of rows compared with normal GROUP BY:
-- Regional subtotals: total sales across all categories within each region.
-- Grand total: total sales across all regions and categories.

-- 2. What does the NULL in category represent?
-- When region contains a region name but category is NULL, it represents the regional subtotal.
-- For example:
-- region	category	total_sales
-- North	Groceries	4950.00
-- North	Stationery	21600.00
-- North	Category Total	1696950.00
-- The Category Total row combines all category sales within North

-- 3. What does the final NULL, NULL row represent?
-- The final NULL, NULL row represents the grand total of sales across all regions and categories.

-- 9. Regional + Category Sales with Percentage of
-- Grand Total
-- Using ROLLUP , calculate:
-- Region
-- Category
-- Total Sales
-- Percentage of Grand Total
-- For example:
-- Region Category Sales % of Total
-- ------- ------------- --------- ----------
-- North Electronics 500000 25.0%
-- North Furniture 200000 10.0%
-- North NULL 700000 35.0%
-- South Electronics 600000 30.0%
-- ...
-- NULL NULL 2000000 100.0%
-- Challenge: Use a window function such as:
-- SUM(...) OVER()
-- alongside ROLLUP

USE SalesAnalyticsDB;
GO


SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        ELSE r.region
    END AS Region,

    CASE
        WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
        WHEN GROUPING(c.category) = 1 THEN 'Region Total'
        ELSE c.category
    END AS Category,

    SUM(s.amount) AS Sales,

    CAST(
        SUM(s.amount) * 100.0 /
        MAX(
            CASE
                WHEN GROUPING(r.region) = 1
                 AND GROUPING(c.category) = 1
                THEN SUM(s.amount)
            END
        ) OVER()
        AS DECIMAL(5, 1)
    ) AS [Percentage of Total]

FROM dbo.Sales s
INNER JOIN dbo.Regions r
    ON s.region_id = r.region_id
INNER JOIN dbo.Products p
    ON s.product_id = p.product_id
INNER JOIN dbo.Categories c
    ON p.category_id = c.category_id

GROUP BY
    ROLLUP(r.region, c.category);

-- 10. CUBE — Region and Category
-- Using CUBE , calculate total sales by:
--     Region
--     Category
-- Your result should contain all combinations:
--     Region + Category
--     Region
--     Category
--     Grand Total
-- Think carefully about how this differs from:
-- ROLLUP(region, category)

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN CASE
            WHEN GROUPING(c.category) = 1 THEN 'Grand Total'
            ELSE 'All Regions'
        END
        ELSE r.region
    END AS Region,
    CASE
        WHEN GROUPING(c.category) = 1 THEN CASE
            WHEN GROUPING(r.region) = 1 THEN 'Grand Total'
            ELSE 'All Categories'
        END
        ELSE c.category
    END AS Category,
    SUM(s.amount) AS TotalSales
FROM dbo.Sales s
    JOIN dbo.Regions r ON s.region_id = r.region_id
    JOIN dbo.Products p ON s.product_id = p.product_id
    JOIN dbo.Categories c ON p.category_id = c.category_id
GROUP BY
    CUBE (r.region, c.category);

-- 11. CUBE — Region, Category and
-- Salesperson
-- Using CUBE , calculate total sales across:
--     region
--     category
--     salesperson
-- You should obtain aggregations such as:
--     Region + Category + Salesperson
--     Region + Category
--     Region + Salesperson
--     Category + Salesperson
--     Region
--     Category
--     Salesperson
--     Grand Total
-- Challenge: How many possible grouping combinations should CUBE produce?

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'All Regions'
        ELSE r.region
    END AS Region,
    CASE
        WHEN GROUPING(c.category) = 1 THEN 'All Categories'
        ELSE c.category
    END AS Category,
    CASE
        WHEN GROUPING(sp.salesperson) = 1 THEN 'All Salespeople'
        ELSE sp.salesperson
    END AS Salesperson,
    SUM(s.amount) AS TotalSales
FROM
    dbo.Sales AS s
    INNER JOIN dbo.Regions AS r ON s.region_id = r.region_id
    INNER JOIN dbo.Products AS p ON s.product_id = p.product_id
    INNER JOIN dbo.Categories AS c ON p.category_id = c.category_id
    INNER JOIN dbo.Salespeople AS sp ON s.salesperson_id = sp.salesperson_id
GROUP BY
    CUBE (
        r.region,
        c.category,
        sp.salesperson
    );

-- 12. Identify Subtotals vs Grand Total
-- Using:
-- CUBE(region, category)
-- return:
--     Region
--     Category
--     TotalSales
-- Then add a fourth column called:
--     Level
-- It should display:
--     Detail
--     Region Subtotal
--     Category Subtotal
--     Grand Total
-- Hint
-- Research/use:
--     GROUPING()
-- You will need to distinguish between:
--     NULL because of aggregation
--     and
--     NULL that actually exists in the underlying data

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'All Regions'
        ELSE r.region
    END AS Region,
    CASE
        WHEN GROUPING(c.category) = 1 THEN 'All Categories'
        ELSE c.category
    END AS Category,
    SUM(s.amount) AS TotalSales,
    CASE
        WHEN GROUPING(r.region) = 1
        AND GROUPING(c.category) = 1 THEN 'Grand Total'
        WHEN GROUPING(r.region) = 1 THEN 'Category Subtotal'
        WHEN GROUPING(c.category) = 1 THEN 'Region Subtotal'
        ELSE 'Detail'
    END AS Level
FROM dbo.Sales AS s
    INNER JOIN dbo.Regions AS r ON s.region_id = r.region_id
    INNER JOIN dbo.Products AS p ON s.product_id = p.product_id
    INNER JOIN dbo.Categories AS c ON p.category_id = c.category_id
GROUP BY
    CUBE (r.region, c.category)
ORDER BY GROUPING(r.region), r.region, GROUPING(c.category), c.category;
GO

-- 13. GROUPING_ID() Challenge
-- Using:
--     CUBE(region, category, salesperson)
-- return:
--     Region
--     Category
--     Salesperson
--     TotalSales
--     GroupingLevel
-- Use:
--     GROUPING_ID() to determine the aggregation level.
--     Your goal is to understand why different combinations produce different GROUPING_ID() values.
-- For example, investigate the meaning of values such as:
--     0
--     1
--     2
--     3
--     4
--     5
--     6
--     7
-- Don't just memorize them—work out what each represents.

USE SalesAnalyticsDB;
GO

SELECT
    CASE
        WHEN GROUPING(r.region) = 1 THEN 'All Regions'
        ELSE r.region
    END AS Region,
    CASE
        WHEN GROUPING(c.category) = 1 THEN 'All Categories'
        ELSE c.category
    END AS Category,
    CASE
        WHEN GROUPING(sp.salesperson) = 1 THEN 'All Salespeople'
        ELSE sp.salesperson
    END AS Salesperson,
    SUM(s.amount) AS TotalSales,
    CASE GROUPING_ID (
            r.region,
            c.category,
            sp.salesperson
        )
        WHEN 0 THEN 'Detail (Region + Category + Salesperson)'
        WHEN 1 THEN 'Region + Category Subtotal'
        WHEN 2 THEN 'Region + Salesperson Subtotal'
        WHEN 3 THEN 'Region Subtotal'
        WHEN 4 THEN 'Category + Salesperson Subtotal'
        WHEN 5 THEN 'Category Subtotal'
        WHEN 6 THEN 'Salesperson Subtotal'
        WHEN 7 THEN 'Grand Total'
    END AS AggregationLevel
FROM
    dbo.Sales AS s
    INNER JOIN dbo.Regions AS r ON s.region_id = r.region_id
    INNER JOIN dbo.Products AS p ON s.product_id = p.product_id
    INNER JOIN dbo.Categories AS c ON p.category_id = c.category_id
    INNER JOIN dbo.Salespeople AS sp ON s.salesperson_id = sp.salesperson_id
GROUP BY
    CUBE (
        r.region,
        c.category,
        sp.salesperson
    )
ORDER BY GROUPING_ID (
        r.region, c.category, sp.salesperson
    ), r.region, c.category, sp.salesperson;

-- 14. Monthly Sales with ROLLUP
-- Create a monthly sales report using:
--     Year
--     Month
--     Region
-- Using ROLLUP , produce:
--     Year
--     Month
--     Region
--     TotalSales
-- You should have aggregation levels such as:
--     2026 January North ...
--     2026 January South ...
--     2026 January NULL ← January subtotal
--     2026 February North ...
--     2026 February South ...
--     2026 February NULL ← February subtotal
--     2026 NULL NULL ← Year subtotal
--     NULL NULL NULL ← Grand total
-- Challenge
-- Use:
--     YEAR(sale_date)
--     MONTH(sale_date)
-- or preferably create a proper month expression.

USE SalesAnalyticsDB;
GO

SELECT 
    CASE 
        WHEN GROUPING(YEAR(s.sale_date)) = 1 THEN 'All Years'
        ELSE CAST(YEAR(s.sale_date) AS VARCHAR(10))
    END AS [Year],
    CASE 
        WHEN GROUPING(YEAR(s.sale_date)) = 1 THEN 'Grand Total'
        WHEN GROUPING(MONTH(s.sale_date)) = 1 THEN 'Year Subtotal'
        ELSE DATENAME(MONTH, s.sale_date)
    END AS [Month],
    CASE 
        WHEN GROUPING(YEAR(s.sale_date)) = 1 THEN '-'
        WHEN GROUPING(MONTH(s.sale_date)) = 1 THEN '-'
        WHEN GROUPING(r.region) = 1 THEN 'Month Subtotal'
        ELSE r.region
    END AS Region,
    SUM(s.amount) AS TotalSales
FROM dbo.Sales s
INNER JOIN dbo.Regions r 
    ON s.region_id = r.region_id
GROUP BY ROLLUP (
    YEAR(s.sale_date),
    (MONTH(s.sale_date), DATENAME(MONTH, s.sale_date)),
    r.region
)
ORDER BY 
    GROUPING(YEAR(s.sale_date)),
    YEAR(s.sale_date),
    GROUPING(MONTH(s.sale_date)),
    MONTH(s.sale_date),
    GROUPING(r.region),
    r.region;