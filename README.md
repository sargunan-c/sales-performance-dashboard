# Sales Performance Dashboard — Revenue, Products & Regional Trends

An end-to-end Business Intelligence and Data Analytics portfolio project analyzing **51,290** global retail transactions (`2011–2014`) across **13 regions**, **7 markets**, and **3 product categories** to uncover revenue drivers, discount-driven margin erosion, and regional performance trends.

---

## Business Problem & Objectives

Global retail leadership needs a unified, interactive view of sales performance across regions, product categories, and time to answer four core questions:
1. What are total revenue, profit, order volume, and average order value across the multi-year period?
2. Which products and sub-categories drive revenue versus which ones erode profitability?
3. How do heavy discounts impact unit and category margins?
4. Which regions are growing, slowing, or experiencing declining revenue or margin compression?

---

## Tools & Technologies

- **Data Inspection & Cleaning**: Python 3.12 (`csv`, `zipfile`, `datetime`) & Excel inspection
- **SQL Analytics**: SQLite (`3.49.1`) — 12 validated analytical queries (`CTE`s, window functions, `CASE WHEN`, date aggregations)
- **BI & Data Modeling**: Power BI Desktop (`2.160.1151.0`), Power BI Project (`.pbip`), **TMDL** (Semantic Model), **PBIR** (Enhanced Report Format)
- **Calculations & Styling**: DAX (14 core/time-intelligence measures + 3 conditional color measures) & custom Power BI Theme JSON

---

## Dataset Description & Attribution

- **Source**: Global Superstore public retail dataset (`data/raw/Global_Superstore2.csv` and `data/raw/Global_Superstore2.xlsx`).
- **Scope**: `51,290` line-item records (`25,035` distinct orders, `1,590` customers, `10,292` products) spanning `2011-01-01` to `2014-12-31`.
- **Data Cleaning Summary** ([full report](documentation/data_cleaning_report.md)):
  - Converted encoding from `cp1252` to `UTF-8` (`data/processed/Global_Superstore_Cleaned.csv`).
  - Standardized `Order Date` and `Ship Date` from `DD-MM-YYYY` to ISO `YYYY-MM-DD` (0 invalid dates).
  - Standardized `41,296` missing non-US `Postal Code` values to `"Not Provided"` and trimmed `16` `Product Name` whitespace anomalies.
  - Preserved all `51,290` valid records (including `38` multi-line `(Order ID, Product ID)` pairs with distinct `Row ID`s) with exact numeric reconciliation.

---

## Verified KPI Definitions & Baseline Results

All metrics below are reconciled between `Global_Superstore_Cleaned.csv`, `sql/sales_analysis.sql`, and the Power BI semantic model (unfiltered `2011–2014`):

| KPI | DAX / SQL Definition | Verified Value |
|---|---|---|
| **Total Revenue** | `SUM('Global_Superstore_Cleaned'[Sales])` | **$12,642,501.91** |
| **Total Profit** | `SUM('Global_Superstore_Cleaned'[Profit])` | **$1,467,457.29** |
| **Total Orders** | `DISTINCTCOUNT('Global_Superstore_Cleaned'[Order ID])` | **25,035** |
| **Total Quantity** | `SUM('Global_Superstore_Cleaned'[Quantity])` | **178,312** |
| **Average Order Value (AOV)** | `DIVIDE([Total Revenue], [Total Orders], 0)` | **$504.99** |
| **Profit Margin %** | `DIVIDE([Total Profit], [Total Revenue], 0)` | **11.61%** |

---

## Dashboard Pages & Features

The Power BI report (`powerbi/Sales_Performance_Dashboard.pbip`) contains **3 pages (27 visuals)** styled with [Sales_Performance_Theme.json](powerbi/Sales_Performance_Theme.json):

1. **Executive Overview**:
   - **KPIs**: Total Revenue, Total Profit, Total Orders, Average Order Value.
   - **Visuals**: Monthly Revenue Trend (with trend line & MoM Growth tooltips), Revenue by Category (donut chart), Quarterly Revenue vs. Profit (clustered column chart).
   - **Slicers**: `Dim_Date[Date]` (Between), `Dim_Date[Year]` (Tile), `Region` (Dropdown).
2. **Product Performance**:
   - **Visuals**: Top 10 Products by Revenue, Top 10 Products by Profit, Sub-Category Revenue & Profit Margin % (combo chart with negative-profit `#C62828` conditional formatting), Discount vs. Profit scatter plot (`Y = $0` and `X = 20%` reference lines).
   - **Slicers**: `Category`, `Sub-Category`, `Year`.
3. **Regional Performance**:
   - **Visuals**: Region-wise Revenue, Region-wise Profit (colored by margin tier: `<5%` `#C62828`, `5–10%` `#ED6C02`, `>=10%` `#008080`), Regional Sales & Margin Comparison matrix (negative YoY growth font formatting + Profit Margin data bars), Monthly Regional Revenue Trends.
   - **Slicers**: `Year`, `Market`, `Category`.

---

## SQL Analysis & DAX Implementation

- **SQL Analysis** ([sales_analysis.sql](sql/sales_analysis.sql)): 12 executable SQLite queries covering overall KPIs, monthly revenue & MoM growth (`LAG`), regional revenue/profit/margin tiers (`CASE WHEN`), Top 10 products, category performance, annual YoY regional growth (`2011–2014`), discount tier impact, and sub-category profitability.
- **DAX & Date Model** ([dax_measures.dax](powerbi/dax_measures.dax) & [Dim_Date.tmdl](powerbi/Sales_Performance_Dashboard.SemanticModel/definition/tables/Dim_Date.tmdl)):
  - Dedicated `Dim_Date` table (`2011-01-01` to `2014-12-31`) marked as Date Table, linked `1:*` to `Global_Superstore_Cleaned[Order Date]`, with chronological `SortByColumn` on `Month Name` and `Year-Month`.
  - 14 analytical & time-intelligence measures (`DATEADD`, `SAMEPERIODLASTYEAR`, `MoM Growth %`, `YoY Growth %`) plus 3 conditional color measures.

---

## Key Business Insights

Full supporting evidence and recommendations are documented in [business_insights.md](documentation/business_insights.md):

1. **Regional Margin Erosion & Historical Declines**: While all 13 regions grew YoY in 2014, **North Asia** (`-21.68%`) and **West** (`-5.35%`) experienced annual revenue declines in 2012. **Southeast Asia** generates `$884,423.17` in revenue (`7.00%` share) but only `$17,852.33` in profit (**2.02% margin**) due to a **27.21%** average discount.
2. **Heavy Discounting (>20%) Destroys $814.68K in Profit**: Orders with `0%` discount earn a **25.32%** margin and `1%–20%` earn **13.75%**, whereas `21%–40%` (`-$187,271.06`) and `>40%` (`-$627,411.02`) discounts destroy **`$814,682.08`** in net profit across `22.09%` of line items.
3. **Furniture's "Tables" Is the Sole Loss-Making Sub-Category**: Out of 17 sub-categories, **Tables** is the only one with negative net profit (**`-$64,083.39`**, `-8.46%` margin, `29.07%` average discount), pulling Furniture's overall margin down to `6.94%`.

---

## Screenshots

> **Note**: Dashboard screenshots are pending capture (see [SCREENSHOT_CHECKLIST.md](assets/screenshots/SCREENSHOT_CHECKLIST.md)). Place exported PNGs in `assets/screenshots/` using the filenames below:

- **Executive Overview**: `assets/screenshots/01_executive_overview.png`
- **Product Performance**: `assets/screenshots/02_product_performance.png`
- **Regional Performance**: `assets/screenshots/03_regional_performance.png`

---

## Project Structure

```text
Sales-Performance-Dashboard/
├── .gitignore
├── README.md
├── assets/
│   └── screenshots/
│       └── SCREENSHOT_CHECKLIST.md
├── data/
│   ├── raw/
│   │   ├── Global_Superstore2.csv
│   │   └── Global_Superstore2.xlsx
│   └── processed/
│       └── Global_Superstore_Cleaned.csv
├── documentation/
│   ├── business_insights.md
│   ├── data_cleaning_report.md
│   └── project_summary.md
├── powerbi/
│   ├── Sales_Performance_Dashboard.pbip
│   ├── Sales_Performance_Dashboard.Report/
│   ├── Sales_Performance_Dashboard.SemanticModel/
│   ├── Sales_Performance_Theme.json
│   ├── dashboard_build_guide.md
│   └── dax_measures.dax
└── sql/
    └── sales_analysis.sql
```

---

## How to Open & Explore

1. Clone this repository and open `powerbi/Sales_Performance_Dashboard.pbip` in **Power BI Desktop** (version `2.160+` recommended with PBIP/TMDL/PBIR enabled).
2. If opening on a different machine, update the CSV file path in **Transform data → Data source settings** (or in `powerbi/Sales_Performance_Dashboard.SemanticModel/definition/tables/Global_Superstore_Cleaned.tmdl`) to point to your local `data/processed/Global_Superstore_Cleaned.csv`, then click **Refresh**.
3. To run the SQL analysis independently, load `data/processed/Global_Superstore_Cleaned.csv` into SQLite as table `superstore_sales` and execute `sql/sales_analysis.sql`.

---

## Limitations & Future Improvements

- **Local CSV Source Path**: `Global_Superstore_Cleaned.tmdl` currently references the author's local Windows path (`Csv.Document(File.Contents(...))`); future iterations can parameterize the folder path via a Power Query parameter.
- **Static Historical Window**: The dataset covers `2011–2014` (`Ship Date` through `2015-01-07`); connecting to a live database or incremental refresh pipeline would enable ongoing tracking.
- **Customer Cohort & Shipping SLA Analysis**: Adding RFM customer segmentation and `Ship Date - Order Date` fulfillment SLA visuals would deepen operational insights.
