-- ============================================================================
-- Sales Performance Dashboard — SQL Business Analysis (SQLite Compatible)
-- Dataset: Global_Superstore_Cleaned.csv (51,290 records, 2011-2014)
-- Table: superstore_sales
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Total Revenue
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(Sales), 2) AS total_revenue
FROM superstore_sales;

-- ----------------------------------------------------------------------------
-- 2. Total Profit
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(Profit), 2) AS total_profit
FROM superstore_sales;

-- ----------------------------------------------------------------------------
-- 3. Total Orders (Distinct Order IDs and Total Line Items)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(DISTINCT "Order ID") AS total_orders,
    COUNT(*) AS total_line_items,
    SUM(Quantity) AS total_quantity
FROM superstore_sales;

-- ----------------------------------------------------------------------------
-- 4. Average Order Value (AOV) & Overall Profit Margin %
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(Sales), 2) AS total_revenue,
    COUNT(DISTINCT "Order ID") AS total_orders,
    ROUND(SUM(Sales) / COUNT(DISTINCT "Order ID"), 2) AS average_order_value,
    ROUND(SUM(Profit) * 100.0 / SUM(Sales), 2) AS overall_profit_margin_pct
FROM superstore_sales;

-- ----------------------------------------------------------------------------
-- 5. Monthly Revenue Trends (YYYY-MM) with MoM Growth %
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        strftime('%Y-%m', "Order Date") AS order_month,
        CAST(strftime('%Y', "Order Date") AS INTEGER) AS order_year,
        ROUND(SUM(Sales), 2) AS monthly_revenue,
        ROUND(SUM(Profit), 2) AS monthly_profit,
        COUNT(DISTINCT "Order ID") AS monthly_orders
    FROM superstore_sales
    GROUP BY strftime('%Y-%m', "Order Date")
)
SELECT
    order_month,
    order_year,
    monthly_revenue,
    monthly_profit,
    monthly_orders,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY order_month)) * 100.0
        / NULLIF(LAG(monthly_revenue) OVER (ORDER BY order_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY order_month;

-- ----------------------------------------------------------------------------
-- 6. Region-Wise Revenue and Profit
-- ----------------------------------------------------------------------------
SELECT
    Region,
    COUNT(DISTINCT "Order ID") AS total_orders,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Sales) * 100.0 / (SELECT SUM(Sales) FROM superstore_sales), 2) AS revenue_share_pct
FROM superstore_sales
GROUP BY Region
ORDER BY total_revenue DESC;

-- ----------------------------------------------------------------------------
-- 7. Top 10 Products by Revenue
-- ----------------------------------------------------------------------------
SELECT
    "Product ID",
    "Product Name",
    Category,
    "Sub-Category",
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY "Product ID", "Product Name", Category, "Sub-Category"
ORDER BY total_revenue DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- 8. Category-Wise Sales Performance
-- ----------------------------------------------------------------------------
SELECT
    Category,
    COUNT(DISTINCT "Order ID") AS total_orders,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS profit_margin_pct,
    ROUND(AVG(Discount) * 100.0, 2) AS avg_discount_pct
FROM superstore_sales
GROUP BY Category
ORDER BY total_revenue DESC;

-- ----------------------------------------------------------------------------
-- 9. Profit Margin by Region (with Performance Tier Classification)
-- ----------------------------------------------------------------------------
SELECT
    Region,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS profit_margin_pct,
    ROUND(AVG(Discount) * 100.0, 2) AS avg_discount_pct,
    CASE
        WHEN (SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0)) >= 15.0 THEN 'High Margin (>=15%)'
        WHEN (SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0)) >= 10.0 THEN 'Healthy Margin (10-15%)'
        WHEN (SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0)) >= 5.0  THEN 'Low Margin (5-10%)'
        ELSE 'Critical / Underperforming (<5%)'
    END AS margin_tier
FROM superstore_sales
GROUP BY Region
ORDER BY profit_margin_pct DESC;

-- ----------------------------------------------------------------------------
-- 10. Revenue Growth and Declining Regions (Annual YoY Comparison 2011-2014)
-- ----------------------------------------------------------------------------
WITH regional_yearly AS (
    SELECT
        Region,
        ROUND(SUM(CASE WHEN strftime('%Y', "Order Date") = '2011' THEN Sales ELSE 0 END), 2) AS rev_2011,
        ROUND(SUM(CASE WHEN strftime('%Y', "Order Date") = '2012' THEN Sales ELSE 0 END), 2) AS rev_2012,
        ROUND(SUM(CASE WHEN strftime('%Y', "Order Date") = '2013' THEN Sales ELSE 0 END), 2) AS rev_2013,
        ROUND(SUM(CASE WHEN strftime('%Y', "Order Date") = '2014' THEN Sales ELSE 0 END), 2) AS rev_2014
    FROM superstore_sales
    GROUP BY Region
)
SELECT
    Region,
    rev_2011,
    rev_2012,
    rev_2013,
    rev_2014,
    ROUND((rev_2012 - rev_2011) * 100.0 / NULLIF(rev_2011, 0), 2) AS yoy_2012_pct,
    ROUND((rev_2013 - rev_2012) * 100.0 / NULLIF(rev_2012, 0), 2) AS yoy_2013_pct,
    ROUND((rev_2014 - rev_2013) * 100.0 / NULLIF(rev_2013, 0), 2) AS yoy_2014_pct,
    CASE
        WHEN rev_2014 < rev_2013 THEN 'Declining (2013-2014)'
        WHEN (rev_2014 - rev_2013) * 100.0 / NULLIF(rev_2013, 0) < 15.0 THEN 'Slowing Growth (<15%)'
        ELSE 'Strong Growth (>=15%)'
    END AS growth_status_2014
FROM regional_yearly
ORDER BY yoy_2014_pct ASC;

-- ----------------------------------------------------------------------------
-- 11. Supplemental Analysis: Discount Impact on Profitability
-- ----------------------------------------------------------------------------
SELECT
    CASE
        WHEN Discount = 0 THEN '0% (No Discount)'
        WHEN Discount <= 0.20 THEN '1% - 20% (Low)'
        WHEN Discount <= 0.40 THEN '21% - 40% (Moderate)'
        ELSE '> 40% (Heavy)'
    END AS discount_tier,
    COUNT(*) AS line_items,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY discount_tier
ORDER BY profit_margin_pct DESC;

-- ----------------------------------------------------------------------------
-- 12. Supplemental Analysis: Sub-Category Profitability
-- ----------------------------------------------------------------------------
SELECT
    Category,
    "Sub-Category",
    COUNT(*) AS line_items,
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS profit_margin_pct,
    ROUND(AVG(Discount) * 100.0, 2) AS avg_discount_pct
FROM superstore_sales
GROUP BY Category, "Sub-Category"
ORDER BY total_profit ASC;
