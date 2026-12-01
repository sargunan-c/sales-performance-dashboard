# Project Summary — Sales Performance Dashboard

## Overview
This project analyzes **51,290** global retail sales records (**25,035** unique orders across **13** regions and **3** product categories from **2011-01-01** to **2014-12-31**) to deliver an end-to-end Business Intelligence solution spanning data cleaning, SQL analytics, Power BI dashboard design, DAX modeling, and actionable business recommendations.

## Key Metrics (Verified)
- **Total Revenue**: `$12,642,501.91`
- **Total Profit**: `$1,467,457.29`
- **Overall Profit Margin**: `11.61%`
- **Total Orders**: `25,035` (`51,290` line items, `178,312` units sold)
- **Average Order Value (AOV)**: `$504.99`

## Phase Completion & Validation
1. **Data Inspection & Cleaning**: Inspected both `Global_Superstore2.csv` and `Global_Superstore2.xlsx` (51,290 rows each). Converted encoding from `cp1252` to `UTF-8`, standardized `Order Date` and `Ship Date` to ISO `YYYY-MM-DD`, standardized 41,296 missing `Postal Code` values to `"Not Provided"`, trimmed 16 `Product Name` whitespace anomalies, and preserved all 51,290 valid records with exact numeric reconciliation.
2. **SQL Analysis**: Authored and executed 12 SQLite-validated queries in `sql/sales_analysis.sql` covering KPIs, monthly trends with MoM growth, regional revenue/profit/margins, top 10 products, category performance, YoY regional growth/decline, discount tier impact, and sub-category profitability.
3. **Power BI & DAX**: Created `powerbi/dax_measures.dax` (including `Dim_Date` table, `1:*` relationship, core KPIs, MoM & YoY time intelligence, and conditional formatting measures) and `powerbi/dashboard_build_guide.md` for a 3-page interactive dashboard.
4. **Business Insights**: Documented 3 quantified insights in `documentation/business_insights.md` covering regional growth/margin erosion (Southeast Asia at 2.02% margin; historical 2012 declines in North Asia -21.68% and West -5.35%), discount profit leakage (`-$814,682.08` on >20% discounts), and Furniture's `Tables` sub-category (`-$64,083.39` loss).

## Environment Limitation
- **Power BI Desktop (`.pbix`)**: Power BI Desktop is not installed in this execution environment, so a `.pbix` binary file was not generated directly. All cleaned data, DAX measures, data model specifications, and visual configurations are complete and ready to load into Power BI Desktop.
