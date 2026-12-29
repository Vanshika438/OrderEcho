# OrderEcho: E-Commerce Customer Retention & Delivery Intelligence

An end-to-end data analytics project on the **Olist Brazilian E-Commerce** dataset (96,470 delivered orders). It uses **Python**, **SQLite** and **SQL** to explore why customers rarely return and how late deliveries relate to retention and revenue.

## Key Takeaways

- **97.0%** of customers bought only once.
- Customers whose first order arrived late repeated less often (**2.49%** vs. **3.04%**).
- Orders valued at 100 and above account for **77.48%** of revenue.

## Business Questions

1. What share of customers are repeat vs. one-time buyers?
2. Which states have the highest late-delivery rates and the most revenue exposed?
3. Which product categories are driving month-over-month (MoM) revenue growth?
4. Is a late first delivery associated with a lower repeat-purchase rate?
5. How is revenue distributed across value tiers?

## Tech Stack

- **Python (Pandas, NumPy):** data cleaning, type casting, feature engineering
- **SQLite:** local analytical database (`olist.db`)
- **SQL:** JOINs, CTEs, `LAG()`, `ROW_NUMBER()`, conditional aggregation

## Project Structure

```text
OrderEcho/
├── data/                     # Raw Kaggle CSVs (gitignored)
├── 01_data_cleaning.ipynb    # Cleans CSVs, engineers features, builds olist.db
├── 02_business_queries.sql   # 6 core business queries
├── olist.db                  # Generated SQLite database (gitignored)
├── .gitignore
└── README.md
```

## Data Cleaning & Feature Engineering

- Filtered `orders` to `order_status == 'delivered'`, then dropped rows with missing delivery dates (96,470 orders retained).
- Converted purchase, delivery and estimated-delivery columns with `pd.to_datetime(..., errors='coerce')` and deduplicated on `order_id`.
- Merged Portuguese category names with English translations and labelled missing categories `unknown`, so their revenue is kept.

| Feature | Definition |
| --- | --- |
| `delivery_delay_days` | Actual minus estimated delivery date. Negative means early (median -12, mean -11.88, range -147 to +188). |
| `is_late` | `1` if late, `0` if on time. |
| `total_item_value` | `price + freight_value` |
| `order_value_bucket` | `Low` (<100), `Medium` (100-300), `High` (>300) |

Monetary values are in Brazilian reais (BRL).

## Key Business Insights

### 1. Customer Retention
Of **93,350** unique customers, **90,549 (97.0%)** bought once and only **2,801 (3.0%)** returned.

**Recommendation:** Test post-purchase campaigns, such as a 10% next-order coupon 7 days after delivery.

### 2. Regional Late Rates
**AL (21.41%)**, **MA (17.43%)** and **SE (15.22%)** have the highest late rates. **RJ** has the highest late volume: **1,495** orders (12.11%).

**Recommendation:** Audit carriers in AL, MA and SE, and prioritise RJ for logistics improvements.

### 3. Category Growth (MoM)
- `food` grew **+146.37%** in Jul 2018 and **+141.97%** in Aug 2018.
- `construction_tools_construction` grew **+50.4%** (22,917.16).
- Uncategorised products (`unknown`) accounted for 5,222.03 in Jul 2018.

**Recommendation:** Investigate what is driving these categories before investing further, and require category tagging at seller onboarding.

### 4. Delivery and Retention

| First order | Customers | Repeat customers | Repeat rate |
| --- | --- | --- | --- |
| On time | 86,997 | 2,643 | 3.04% |
| Late | 6,353 | 158 | 2.49% |

The repeat rate is about **18% lower** (relative) after a late first order. This is an association, not proof of cause, and repeat rates are low even when delivery is on time.

**Recommendation:** Reduce avoidable first-order delays and pair this with retention marketing.

### 5. Value Tiers

| Tier | Share of revenue |
| --- | --- |
| Low (<100) | 22.53% |
| Medium (100-300) | 44.10% |
| High (>300) | 33.38% |

The Low tier has the highest count (**51,739**), with average freight of 14.91.

**Recommendation:** Test bundles or a free-shipping threshold (for example, 150) to raise basket value.

### 6. Revenue Exposure
**SP** leads revenue (**5.77M**, 5.05% late). **RJ** is second (**2.06M**) with a **13.31%** item-level late rate (1,644 late items).

**Recommendation:** Protect the RJ market with delivery SLAs and evaluate regional fulfilment hubs.

## How to Run Locally

1. Clone the repository and install the dependencies:
   ```bash
   pip install pandas numpy jupyter
   ```
2. Download the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle and extract the CSVs into `data/`.
3. Run all cells in `01_data_cleaning.ipynb` to generate `olist.db`.
4. Open `02_business_queries.sql` in VS Code with a SQLite extension, connect to `olist.db` and run the queries.