# Power BI Dashboard Construction Guide

> [!NOTE]
> Power BI Desktop is not installed in the execution environment, so a `.pbix` binary file was not generated automatically. Every data preparation, modeling, DAX, and visual configuration step below is validated against `data/processed/Global_Superstore_Cleaned.csv` and ready for direct implementation in Power BI Desktop.

---

## 1. Data Import & Power Query Setup

1. Open **Power BI Desktop** -> **Get Data** -> **Text/CSV**.
2. Select `data/processed/Global_Superstore_Cleaned.csv`.
3. In the preview dialog:
   - **File Origin**: `65001: Unicode (UTF-8)`
   - **Delimiter**: `Comma`
   - Click **Transform Data** to verify column types in Power Query Editor.
4. Verify/Set Data Types:
   - `Row ID`, `Quantity`: **Whole Number**
   - `Order Date`, `Ship Date`: **Date** (ISO `YYYY-MM-DD` parses cleanly)
   - `Sales`, `Discount`, `Profit`, `Shipping Cost`: **Decimal Number** (or **Fixed decimal number** for currency columns)
   - All other columns (`Order ID`, `Postal Code`, `Region`, `Category`, etc.): **Text**
5. Click **Close & Apply**.

---

## 2. Data Model & Date Table

1. Go to **Model view** or **Data view** -> **Modeling** -> **New Table**.
2. Paste the `Dim_Date` formula from [dax_measures.dax](file:///C:/Users/csarg/.gemini/antigravity/scratch/Sales-Performance-Dashboard/powerbi/dax_measures.dax).
3. Select `Dim_Date[Month Name]` -> **Column tools** -> **Sort by column** -> `Month Number`.
4. Select `Dim_Date[Year-Month]` -> **Column tools** -> **Sort by column** -> `Year-Month Sort`.
5. Right-click `Dim_Date` -> **Mark as date table** -> Select `Date`.
6. Create a **One-to-Many (`1:*`)** single-direction relationship:
   - `Dim_Date[Date]` (1) -> `Global_Superstore_Cleaned[Order Date]` (*)
7. Create a dedicated measure table (optional best practice): **Home** -> **Enter Data** -> name it `_Measures`, then add all measures from `dax_measures.dax` into `_Measures` and delete the empty `Column1`.

---

## 3. Design System & Formatting Standards

- **Import Theme**: Go to **View** -> **Themes** -> **Browse for themes** -> select `powerbi/Sales_Performance_Theme.json` to apply the palette, typography, and card styling automatically.
- **Canvas Size**: `16:9` (`1280 x 720` px)
- **Color Palette**:
  - Primary Navy (Headers / Primary Series): `#1B365D`
  - Accent Teal (Profit / Secondary Series): `#008080`
  - Positive Green: `#2E7D32`
  - Warning Amber: `#ED6C02`
  - Alert Red (Negative Profit / Declining): `#C62828`
  - Neutral Canvas Background: `#F5F7FA`
  - Card Background: `#FFFFFF` with subtle `1px` border `#E0E4E8` and `8px` corner radius
- **Typography**: `Segoe UI` — Page Title `18pt Bold`, Section Headers `12pt Semibold`, KPI Values `24pt Bold`, Axis/Labels `10pt Regular`.
- **Expected Baseline Totals (Unfiltered 2011–2014)** — use these to verify your import:
  - Total Revenue: `$12,642,501.91`
  - Total Profit: `$1,467,457.29`
  - Total Orders: `25,035`
  - Average Order Value: `$504.99`
  - Profit Margin %: `11.61%`

---

## 4. Page-by-Page Visual Configuration

### Page 1 — Executive Overview

**Header & Slicers (Top Band):**
- **Title Text Box**: `Sales Performance Dashboard — Executive Overview`
- **Slicer 1 (Date)**: `Dim_Date[Date]` (Style: `Between` slider)
- **Slicer 2 (Year)**: `Dim_Date[Year]` (Style: `Tile` / horizontal buttons: `2011`, `2012`, `2013`, `2014`)
- **Slicer 3 (Region)**: `Global_Superstore_Cleaned[Region]` (Style: `Dropdown` with Search enabled)

**KPI Row (4 Cards across top):**
1. **Card 1**: `[Total Revenue]` (Format: `$#,##0`)
2. **Card 2**: `[Total Profit]` (Format: `$#,##0`) + Callout/Subtitle `[Profit Margin %]`
3. **Card 3**: `[Total Orders]` (Format: `#,##0`)
4. **Card 4**: `[Average Order Value]` (Format: `$#,##0.00`)

**Main Visuals:**
1. **Monthly Revenue Trend (Line Chart — Top Left / 60% width)**:
   - X-axis: `Dim_Date[Year-Month]` (sorted by `Year-Month Sort`)
   - Y-axis: `[Total Revenue]`
   - Tooltips: `[Total Profit]`, `[Month-over-Month Growth %]`, `[Total Orders]`
   - Analytics pane: Add Trend line (dashed, `#757575`).
2. **Revenue by Category (Donut or Horizontal Bar Chart — Top Right / 40% width)**:
   - Category/Y-axis: `Global_Superstore_Cleaned[Category]`
   - Values/X-axis: `[Total Revenue]`
   - Data labels: Show value + `% of grand total`.
3. **Revenue and Profit Comparison by Year-Quarter or Category (Clustered Column Chart — Bottom Full Width)**:
   - X-axis: `Dim_Date[Year-Quarter]` (or `Dim_Date[Year]` with drill-down to `Quarter` and `Month Name`)
   - Y-axis: `[Total Revenue]` (`#1B365D`) and `[Total Profit]` (`#008080`)
   - Enable Data Labels with `Auto` display units.

---

### Page 2 — Product Performance

**Slicers (Top Band):**
- `Global_Superstore_Cleaned[Category]` (Tile), `Global_Superstore_Cleaned[Sub-Category]` (Dropdown), `Dim_Date[Year]` (Tile).

**Visuals:**
1. **Top 10 Products by Revenue (Horizontal Bar Chart — Top Left)**:
   - Y-axis: `Global_Superstore_Cleaned[Product Name]`
   - X-axis: `[Total Revenue]`
   - Visual-level Filter: `Product Name` -> Filter type: **Top N** -> Top `10` by `[Total Revenue]`.
   - Tooltips: `[Total Profit]`, `[Profit Margin %]`, `[Total Quantity]`.
2. **Top 10 Products by Profit (Horizontal Bar Chart — Top Right)**:
   - Y-axis: `Global_Superstore_Cleaned[Product Name]`
   - X-axis: `[Total Profit]`
   - Visual-level Filter: `Product Name` -> **Top N** -> Top `10` by `[Total Profit]`.
3. **Category-wise Revenue & Margin (Line and clustered column chart — Bottom Left)**:
   - X-axis: `Global_Superstore_Cleaned[Sub-Category]` (sorted by `[Total Profit]` descending)
   - Column Y-axis: `[Total Revenue]`
   - Line Y-axis: `[Profit Margin %]`
   - Conditional formatting: **Columns -> Color -> fx -> Rules** on `[Total Profit]`: `< 0` -> `#C62828` (highlights `Tables` at `-$64,083.39`), `>= 0` -> `#1B365D`.
4. **Product-wise Profitability & Discount vs. Profit Analysis (Scatter Chart — Bottom Right)**:
   - Values: `Global_Superstore_Cleaned[Product ID]` (or `Sub-Category` for cleaner overview)
   - X-axis: `[Average Discount %]`
   - Y-axis: `[Total Profit]`
   - Size: `[Total Revenue]`
   - Legend: `Global_Superstore_Cleaned[Category]`
   - Analytics pane: Add horizontal constant line at `Y = 0` (`Profit = $0`, red dashed) and vertical constant line at `X = 0.20` (`20% Discount`) to visually expose the loss zone.

---

### Page 3 — Regional Performance

**Slicers (Top Band):**
- `Dim_Date[Year]` (Tile), `Global_Superstore_Cleaned[Market]` (Dropdown), `Global_Superstore_Cleaned[Category]` (Dropdown).

**Visuals:**
1. **Region-wise Revenue (Horizontal Bar Chart — Top Left)**:
   - Y-axis: `Global_Superstore_Cleaned[Region]` (sorted by `[Total Revenue]` desc)
   - X-axis: `[Total Revenue]`
   - Data labels: Enabled.
2. **Region-wise Profit & Margin % (Clustered Bar Chart — Top Right)**:
   - Y-axis: `Global_Superstore_Cleaned[Region]` (sorted by `[Total Profit]` desc)
   - X-axis: `[Total Profit]`
   - Conditional Formatting on Bar Color (Rules based on `[Profit Margin %]`):
     - `< 0.05` (5%): `#C62828` (highlights **Southeast Asia** at `2.02%`)
     - `0.05` to `0.10`: `#ED6C02` (highlights **EMEA** `5.45%`, **South** `8.77%`)
     - `>= 0.10`: `#008080`
3. **Regional Sales Comparison Table / Matrix (Bottom Left)**:
   - Rows: `Global_Superstore_Cleaned[Region]`
   - Values: `[Total Revenue]`, `[Total Profit]`, `[Profit Margin %]`, `[Average Discount %]`, `[Year-over-Year Growth %]`
   - Conditional Formatting: Background/font color on `[Year-over-Year Growth %]` (`< 0` in red to surface historical 2012 declines in **North Asia** `-21.68%` and **West** `-5.35%`) and `[Profit Margin %]` (data bars).
4. **Monthly Regional Trends (Small Multiples or Multi-Line Chart — Bottom Right)**:
   - X-axis: `Dim_Date[Year-Month]`
   - Y-axis: `[Total Revenue]`
   - Legend / Small Multiples: `Global_Superstore_Cleaned[Region]` (Small multiples 3x5 grid is recommended so all 13 regions remain readable without line spaghetti).
