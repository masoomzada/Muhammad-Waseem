# Sales Data Analysis — Sample Dataset Project

**Muhammad Waseem** · BS Mathematics, Bahauddin Zakariya University (BZU), Multan
Portfolio: https://muhammad-waseem-psi.vercel.app/

> **Honest note:** This project uses a **sample dataset created for portfolio
> practice**. It is not real company data. The analysis, code and charts are
> real — every number below was computed by running `analysis.py` on
> `sales_sample.csv`.

## What this project does

Exploratory data analysis of 667 sample e-commerce orders from
January–December 2025 (regions across Pakistan; categories: Electronics,
Fashion, Home & Living, Grocery, Sports), using **Python, Pandas and
Matplotlib**:

1. Load and clean the data (duplicate check, missing-value check, date parsing)
2. Compute KPIs: total revenue, orders, units, average order value
3. Break revenue down by month, category, region and product
4. Generate two charts: revenue by month and revenue by category

## Files

| File | Purpose |
| --- | --- |
| `sales_sample.csv` | Sample dataset (667 orders) |
| `analysis.py` | Python/Pandas analysis script — run it to reproduce everything |
| `sales-chart-month.png` | Revenue by month chart |
| `sales-chart-category.png` | Revenue by category chart |
| `sales-dashboard.xlsx` | Same data as an Excel dashboard (live KPI formulas + native charts) |

## How to run

```bash
pip install pandas matplotlib
python analysis.py
```

## Findings (computed from the sample data)

- **Total revenue:** PKR 4,581,126 from **667 orders** (1,054 units)
- **Average order value:** PKR 6,868
- **Best month:** December 2025 — PKR 546,701
- **Best category:** Electronics — PKR 1,595,447 (**34.8%** of revenue), followed by Fashion (PKR 1,326,331)
- **Best region:** Punjab — PKR 2,130,241 (**46.5%** of revenue), followed by Sindh (PKR 1,207,343)
- **Top product by revenue:** Smart Watch — PKR 559,463
- **Growth:** second-half revenue was **31.9% higher** than the first half

## What I practised

Data cleaning, `groupby` aggregation, date handling, KPI calculation, and
presenting findings with clear charts — the same workflow used in the Excel
dashboard version of this project.
