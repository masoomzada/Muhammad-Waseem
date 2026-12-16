"""
Sales Data Analysis — Muhammad Waseem
======================================
Exploratory analysis of a clearly-labelled SAMPLE e-commerce sales dataset
(sales_sample.csv, generated for portfolio practice — not real company data).

Run:  python analysis.py
Outputs:
  - Printed findings (totals, best month/category/region, average order value)
  - sales-chart-month.png    (revenue by month)
  - sales-chart-category.png (revenue by category)
"""

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

BASE = Path(__file__).resolve().parent
CSV_PATH = BASE / "sales_sample.csv"

# Portfolio palette (matches the website)
NAVY = "#0b1e38"
BLUE = "#2563eb"
TEAL = "#14b8a6"


def load_data() -> pd.DataFrame:
    df = pd.read_csv(CSV_PATH, parse_dates=["date"])
    # Basic cleaning checks a data analyst would do first
    df = df.drop_duplicates(subset="order_id")
    df = df.dropna(subset=["date", "region", "category", "revenue_pkr"])
    df["month"] = df["date"].dt.to_period("M").dt.to_timestamp()
    df["month_label"] = df["date"].dt.strftime("%b %Y")
    return df


def findings(df: pd.DataFrame) -> dict:
    monthly = df.groupby("month")["revenue_pkr"].sum().sort_index()
    by_category = df.groupby("category")["revenue_pkr"].sum().sort_values(ascending=False)
    by_region = df.groupby("region")["revenue_pkr"].sum().sort_values(ascending=False)
    by_product = df.groupby("product")["revenue_pkr"].sum().sort_values(ascending=False)

    best_month = monthly.idxmax()
    first_half = monthly.iloc[:6].sum()
    second_half = monthly.iloc[6:].sum()

    return {
        "orders": int(len(df)),
        "total_revenue": int(df["revenue_pkr"].sum()),
        "total_units": int(df["units"].sum()),
        "avg_order_value": float(df["revenue_pkr"].mean()),
        "best_month_label": best_month.strftime("%B %Y"),
        "best_month_revenue": int(monthly.max()),
        "best_category": by_category.index[0],
        "best_category_revenue": int(by_category.iloc[0]),
        "best_category_share": float(by_category.iloc[0] / by_category.sum() * 100),
        "best_region": by_region.index[0],
        "best_region_revenue": int(by_region.iloc[0]),
        "best_region_share": float(by_region.iloc[0] / by_region.sum() * 100),
        "top_product": by_product.index[0],
        "top_product_revenue": int(by_product.iloc[0]),
        "second_half_growth_pct": float((second_half - first_half) / first_half * 100),
        "monthly": monthly,
        "by_category": by_category,
        "by_region": by_region,
    }


def chart_monthly(monthly: pd.Series) -> Path:
    labels = [d.strftime("%b") for d in monthly.index]
    fig, ax = plt.subplots(figsize=(10, 4.6))
    fig.patch.set_facecolor("white")
    ax.set_facecolor("white")
    bars = ax.bar(labels, monthly.values / 1000, color=BLUE, edgecolor=NAVY, linewidth=0.6)
    # Highlight the best month
    best = int(monthly.values.argmax())
    bars[best].set_color(TEAL)
    ax.set_title("Sample Sales Revenue by Month (2025)", fontsize=14, fontweight="bold", color=NAVY)
    ax.set_xlabel("Month")
    ax.set_ylabel("Revenue (PKR thousands)")
    ax.grid(axis="y", linestyle="--", alpha=0.4)
    ax.set_axisbelow(True)
    for spine in ["top", "right"]:
        ax.spines[spine].set_visible(False)
    fig.tight_layout()
    out = BASE / "sales-chart-month.png"
    fig.savefig(out, dpi=160)
    plt.close(fig)
    return out


def chart_category(by_category: pd.Series) -> Path:
    fig, ax = plt.subplots(figsize=(9, 4.6))
    fig.patch.set_facecolor("white")
    ax.set_facecolor("white")
    colors = [TEAL if i == 0 else BLUE for i in range(len(by_category))]
    ax.barh(by_category.index[::-1], by_category.values[::-1] / 1000, color=colors[::-1],
            edgecolor=NAVY, linewidth=0.6)
    ax.set_title("Sample Sales Revenue by Category (2025)", fontsize=14, fontweight="bold", color=NAVY)
    ax.set_xlabel("Revenue (PKR thousands)")
    ax.grid(axis="x", linestyle="--", alpha=0.4)
    ax.set_axisbelow(True)
    for spine in ["top", "right"]:
        ax.spines[spine].set_visible(False)
    fig.tight_layout()
    out = BASE / "sales-chart-category.png"
    fig.savefig(out, dpi=160)
    plt.close(fig)
    return out


def main() -> None:
    df = load_data()
    f = findings(df)

    print("=" * 62)
    print("SALES DATA ANALYSIS — SAMPLE DATASET (portfolio project)")
    print("=" * 62)
    print(f"Orders analysed        : {f['orders']:,}")
    print(f"Total units sold       : {f['total_units']:,}")
    print(f"Total revenue          : PKR {f['total_revenue']:,}")
    print(f"Average order value    : PKR {f['avg_order_value']:,.0f}")
    print(f"Best month             : {f['best_month_label']} "
          f"(PKR {f['best_month_revenue']:,})")
    print(f"Best category          : {f['best_category']} "
          f"(PKR {f['best_category_revenue']:,}, {f['best_category_share']:.1f}% of revenue)")
    print(f"Best region            : {f['best_region']} "
          f"(PKR {f['best_region_revenue']:,}, {f['best_region_share']:.1f}% of revenue)")
    print(f"Top product by revenue : {f['top_product']} (PKR {f['top_product_revenue']:,})")
    print(f"Revenue growth H2 vs H1: {f['second_half_growth_pct']:+.1f}%")
    print()
    print("Revenue by category (PKR):")
    print(f["by_category"].to_string())
    print()
    print("Revenue by region (PKR):")
    print(f["by_region"].to_string())

    m = chart_monthly(f["monthly"])
    c = chart_category(f["by_category"])
    print()
    print(f"Charts saved: {m.name}, {c.name}")


if __name__ == "__main__":
    main()
