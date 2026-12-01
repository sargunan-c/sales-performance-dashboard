# Business Insights Report

All findings below are calculated directly from `data/processed/Global_Superstore_Cleaned.csv` (51,290 records, 2011–2014) and validated via SQLite queries in `sql/sales_analysis.sql`.

---

## Insight 1: Regional Revenue Growth vs. Historical Declines & Southeast Asia Margin Erosion

1. **Business Problem**
   While overall annual revenue grew across all 13 regions in the latest full year (2013 → 2014), two regions experienced sharp annual revenue contractions earlier in the dataset (2011 → 2012), and **Southeast Asia** is currently experiencing severe profit erosion despite strong top-line sales.

2. **Supporting Numerical Evidence**
   - **Latest Year (2013 → 2014)**: Zero regions declined YoY in 2014. The slowest-growing regions were **Caribbean** (`+8.09%`, `$97,598.30` → `$105,491.56`) and **North Asia** (`+11.69%`, `$236,865.46` → `$264,560.33`).
   - **Historical Declines (2011 → 2012)**:
     - **North Asia** revenue declined by **-21.68%** (`$194,526.66` in 2011 → `$152,357.33` in 2012) before rebounding in 2013 (`+55.47%`).
     - **West** revenue declined by **-5.35%** (`$147,883.03` in 2011 → `$139,966.25` in 2012) before recovering in 2013 (`+33.59%`) and 2014 (`+34.05%`).
   - **Critical Profitability Underperformer — Southeast Asia**:
     - Ranks 5th in revenue (`$884,423.17`, **7.00%** of total revenue) with `+43.50%` YoY growth in 2014.
     - Yet generates only `$17,852.33` in total profit — a **2.02% profit margin** (compared to the **11.61%** company average and **19.52%** in North Asia).
     - Average discount in Southeast Asia is **27.21%**, the highest of any region (vs. **4.87%** in North Asia and **0.00%** in Canada).

3. **Possible Explanation**
   Southeast Asia's rapid revenue growth (`+43.50%` in 2014) is being bought through aggressive, unsustainable discounting (`27.21%` average), which wipes out nearly all operating margin. Meanwhile, Caribbean's slowing growth (`+8.09%` in 2014 vs. `+52.15%` in 2013) signals market saturation or competitive pressure.

4. **Recommended Business Action**
   - **Cap regional discounts in Southeast Asia at 15–20%** for standard orders and require manager approval above 20%.
   - Shift Southeast Asia sales incentives from **gross revenue** to **gross profit / margin %** to protect bottom-line contribution.
   - Conduct a targeted customer retention and product-mix review in **Caribbean** and **North Asia** to re-accelerate growth above the 15% benchmark.

---

## Insight 2: Discounts Above 20% Destroy \$814.68K in Profit

1. **Business Problem**
   Heavy discounting is the single largest driver of profit leakage across the business, turning high-volume transactions into net losses.

2. **Supporting Numerical Evidence**
   - **0% Discount** (29,009 line items): `$6,992,410.95` revenue | **`$1,770,695.27` profit** (**25.32%** margin)
   - **1%–20% Discount** (10,953 line items): `$3,719,880.18` revenue | **`$511,444.10` profit** (**13.75%** margin)
   - **21%–40% Discount** (4,367 line items): `$1,083,897.81` revenue | **`-$187,271.06` loss** (**-17.28%** margin)
   - **> 40% Discount** (6,961 line items): `$846,312.97` revenue | **`-$627,411.02` loss** (**-74.13%** margin)
   - Combined, orders with **> 20% discount** (11,328 line items, **22.09%** of all line items) generated `$1,930,210.78` in revenue but **destroyed `$814,682.08` in profit**.

3. **Possible Explanation**
   Discounts above 20% push unit selling prices below landed product + shipping costs (`$1,352,820.69` total shipping cost across the dataset), especially in price-sensitive or competitive markets.

4. **Recommended Business Action**
   - Implement a **hard 20% discount guardrail** in the CRM/ERP quoting workflow, as 1%–20% discounts still yield a healthy **13.75%** profit margin.
   - Replace >20% price cuts with **bundled shipping thresholds** or **volume-based rebates** that preserve unit margin. Eliminating just half of the >20% discount losses would add **~\$407K** in net profit (+27.7% lift to total company profit).

---

## Insight 3: Furniture's "Tables" Sub-Category Is the Sole Loss-Making Line Item Group

1. **Business Problem**
   **Furniture** generates `$4,110,874.19` in revenue (32.52% of total revenue) but delivers only `$285,204.72` in profit (**6.94%** margin), roughly half the margin of **Technology** (`13.99%`) and **Office Supplies** (`13.69%`).

2. **Supporting Numerical Evidence**
   - Out of all **17 sub-categories**, **Tables** is the **only sub-category with negative total profit**:
     - **Tables** (861 line items): `$757,041.92` revenue | **`-$64,083.39` net loss** (**-8.46%** margin) | **29.07% average discount** (highest of any sub-category).
   - Even high-revenue individual products can lose money under heavy discounting — e.g., the #4 top-revenue product, *Cisco TelePresence System EX90 Videoconferencing Unit* (`$22,638.48` revenue), posted a **`-$1,811.08` loss** (`-8.00%` margin).
   - By contrast, **Copiers** (`$1,509,436.27` revenue, `$258,567.55` profit, **17.13%** margin) and **Phones** (`$1,706,824.14` revenue, `$216,717.01` profit, **12.70%** margin) drive Technology's superior profitability.

3. **Possible Explanation**
   Tables carry high physical weight/shipping costs and are subjected to an average **29.07%** discount, which systematically erodes margin below break-even.

4. **Recommended Business Action**
   - Audit **Tables** pricing, vendor cost, and freight structure; **restrict Tables discounts to <=10%** or bundle Tables with higher-margin **Chairs** (`9.35%` margin) and **Bookcases** (`11.04%` margin).
   - Reallocate promotional budget toward high-margin **Technology** (`Copiers`, `Accessories` at `17.30%` margin) and **Office Supplies** (`Appliances` at `14.01%` margin, `Labels` at `20.45%` margin).
