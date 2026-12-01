# Data Inspection & Cleaning Report

## 1. Source Files Inspected
- `data/raw/Global_Superstore2.csv` (`cp1252` / `latin-1` encoding, **51,290** data rows, **24** columns)
- `data/raw/Global_Superstore2.xlsx` (`Sheet1`, **51,290** data rows + 1 header row = 51,291 XML rows, matching the CSV)
- Original raw files were preserved unchanged in `data/raw/`.

## 2. Schema & Data Quality Findings

| Check | Raw Finding | Action Taken | Post-Cleaning Result |
|---|---|---|---|
| **Record Count** | 51,290 rows | Preserved all valid records | **51,290** rows |
| **Encoding** | `cp1252` (failed strict `utf-8` decode at byte `0xe1`) | Converted to standard `UTF-8` | **UTF-8** |
| **Missing Values** | `Postal Code` missing in **41,296** rows (80.51%, all non-US orders; 9,994 US rows populated) | Standardized empty `Postal Code` to `"Not Provided"` | **0** missing values |
| **Whitespace** | `Product Name` had leading/trailing whitespace in **16** rows | Applied `.strip()` across all 24 columns | **0** whitespace issues |
| **Duplicate Row IDs** | 51,290 unique `Row ID`s, 51,290 unique full rows | Retained all records | **51,290** unique `Row ID`s |
| **Multi-Line Order Items** | 38 `(Order ID, Product ID)` pairs appear twice with distinct `Row ID`s and different quantities/amounts | Retained as valid separate line items (not dropped) | Preserved intact |
| **Date Formatting** | `Order Date` (2011-01-01 to 2014-12-31) and `Ship Date` (2011-01-03 to 2015-01-07) in `DD-MM-YYYY` | Standardized to ISO `YYYY-MM-DD`; verified 0 `Ship Date < Order Date` | **51,290** ISO dates |
| **Numeric Validation** | `Sales` > 0 (`0.444` to `22,638.48`), `Quantity` 1–14, `Discount` `0.00`–`0.85`, `Shipping Cost` `0.00`–`933.57` (2 free-shipping rows at `0.00`) | Validated types (`INTEGER` / `REAL`) and preserved exact decimal precision | **0** invalid numerics |
| **Categorical Standardization** | 3 Categories, 17 Sub-Categories, 13 Regions, 7 Markets, 3 Segments, 4 Ship Modes, 4 Order Priorities | Trimmed and verified consistent casing | **100%** standardized |

## 3. Reconciled Totals (Raw vs. Cleaned)

- **Output File**: `data/processed/Global_Superstore_Cleaned.csv`
- **Total Rows**: `51,290`
- **Unique Orders (`Order ID`)**: `25,035`
- **Unique Customers (`Customer ID`)**: `1,590`
- **Unique Products (`Product ID`)**: `10,292`
- **Total Revenue (`Sales`)**: `$12,642,501.9099` (exact match to raw)
- **Total Profit (`Profit`)**: `$1,467,457.2913` (exact match to raw)
- **Total Quantity**: `178,312` (exact match to raw)
- **Total Shipping Cost**: `$1,352,820.6900` (exact match to raw)
- **Average Order Value (AOV)**: `$504.99`
- **Overall Profit Margin**: `11.61%`
