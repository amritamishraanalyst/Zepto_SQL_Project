# Zepto_SQL_Project
# 🛒 Zepto Inventory & Pricing Analysis (SQL)

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)

**An end-to-end SQL data analysis project** exploring pricing strategy, inventory risk, and revenue drivers across a 3,700+ SKU catalog from **Zepto**, a leading Indian quick-commerce (q-commerce) platform.

![Pipeline and schema diagram](schema-diagram.svg)

---

## 📌 Project Overview

Quick-commerce platforms compete on price, discount depth, and product availability. This project simulates the role of a **data analyst supporting a category management team**, using raw SQL to turn a messy product export into decision-ready insights on:

- Which categories drive the most revenue
- Where discounting is being under- or over-used
- Which high-value products are going out of stock
- How inventory risk varies across categories

All analysis is written in **pure SQL (PostgreSQL dialect)** — no external BI tool — to demonstrate strong fundamentals in querying, aggregation, and window functions.

---

## 🗂️ Repository Structure

```
├── zepto.csv                    # Raw dataset (3,732 SKUs, 9 columns)
├── 01_schema_and_setup.sql      # Table creation & data import
├── 02_data_exploration.sql      # Initial EDA — nulls, duplicates, distributions
├── 03_data_cleaning.sql         # Data quality fixes (invalid rows, unit conversion)
├── 04_business_analysis.sql     # Core + advanced business questions
├── schema-diagram.svg           # Pipeline & table schema diagram
├── LICENSE                      # MIT License
└── README.md
```

---

## 🧾 Dataset

| Attribute | Detail |
|---|---|
| Source | [Kaggle](https://www.kaggle.com/) — Zepto product catalog dataset |
| Rows | 3,732 SKUs (3,731 after cleaning) |
| Columns | 9 — category, name, mrp, discountPercent, availableQuantity, discountedSellingPrice, weightInGms, outOfStock, quantity |
| Categories | 14 distinct product categories |

**Column dictionary:**

| Column | Description |
|---|---|
| `sku_id` | Unique identifier per product listing |
| `category` | Product category (e.g. Fruits & Vegetables, Beverages) |
| `name` | Product display name |
| `mrp` | Maximum Retail Price |
| `discountPercent` | Discount applied to MRP |
| `discountedSellingPrice` | Final selling price after discount |
| `availableQuantity` | Units currently in stock |
| `weightInGms` | Product weight in grams |
| `outOfStock` | Boolean stock status |
| `quantity` | Package/unit count |

---

## 🧹 Data Cleaning

Real-world exports are rarely analysis-ready. Two issues were identified and resolved in [`03_data_cleaning.sql`](03_data_cleaning.sql):

1. **Invalid pricing** — 1 row had an MRP of ₹0, which is not a valid retail price. Row removed.
2. **Unit mismatch** — `mrp` and `discountedSellingPrice` were stored in **paise**, not rupees. Converted by dividing by 100 to align with standard currency reporting.

A full null-value and duplicate-SKU audit was also performed during exploration (see [`02_data_exploration.sql`](02_data_exploration.sql)) — no missing values were found across any critical column.

---

## 🔍 Key Insights

> All figures below are direct outputs of the queries in [`04_business_analysis.sql`](04_business_analysis.sql).

**1. Revenue is concentrated in a handful of categories.**
The top 3 categories — *Cooking Essentials, Munchies,* and *Paan Corner/Personal Care* — together account for roughly **40% of total estimated revenue**, despite representing under a quarter of all categories. This is a classic long-tail pattern worth flagging for inventory prioritization.

**2. Discounting doesn't track category value.**
*Fruits & Vegetables* carries the highest average discount (~15.5%) despite being a low-margin, high-turnover category — while several premium categories stay under a 10% average discount, suggesting an opportunity to review discount allocation against category economics.

**3. Stock-outs are heavily skewed toward specific categories.**
*Biscuits* has the highest out-of-stock rate at **~29%**, followed by *Dairy, Bread & Batter* and *Beverages* (~22% each) — versus categories like *Personal Care* and *Paan Corner*, sitting under 7%. This points to a supply-chain risk concentrated in fast-moving perishable/snack categories rather than being evenly distributed.

**4. A handful of high-MRP products are unavailable.**
Several products priced above ₹300 were found out of stock at the time of the snapshot — direct, quantifiable lost-revenue candidates for the ops team to prioritize in restocking.

**5. Duplicate listings are common.**
Over 1,200 product names appear more than once in the catalog (different pack sizes/SKUs) — an important nuance to account for before running any per-product (rather than per-SKU) analysis.

---

## 🧠 Business Questions Answered

| # | Question | Technique |
|---|---|---|
| 1 | Top 10 best-value products by discount % | `ORDER BY ... LIMIT` |
| 2 | High-MRP products currently out of stock | Filtering (`WHERE`) |
| 3 | Premium products (MRP > ₹500) that are under-discounted | Multi-condition filtering |
| 4 | Top 5 categories by average discount % | `GROUP BY`, `AVG()` |
| 5 | Estimated revenue per category | `GROUP BY`, `SUM()` |
| 6 | Best price-per-gram products | Derived metric / calculated column |
| 7 | Weight-tier segmentation (Low / Medium / Bulk) | `CASE WHEN` |
| 8 | Total inventory weight per category | `GROUP BY`, `SUM()` |
| 9 | Top discounted product **within** each category | `DENSE_RANK() OVER (PARTITION BY ...)` |
| 10 | Each category's % share of total revenue | Window function `SUM() OVER ()` |
| 11 | Out-of-stock rate per category | `CASE WHEN` + aggregation ratio |

Questions 9–11 use **CTEs and window functions** to move beyond basic aggregation into ranking and share-of-total analysis — the kind of query patterns used in real analytics workflows.

---

## 🛠️ Tech Stack

- **SQL (PostgreSQL syntax)** — schema design, data cleaning, aggregation, CTEs, window functions
- **CSV** as the raw data source
