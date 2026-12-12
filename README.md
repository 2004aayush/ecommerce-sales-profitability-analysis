# E-commerce Sales and Profitability Analysis

An end-to-end data analysis project using **SQL, Python (Pandas) and Power BI** to analyse sales performance, product profitability, customer behaviour and geographic trends, finished with a 4-page interactive dashboard.

## Objective

- Understand overall sales and profit performance
- Identify the most and least profitable products
- Analyse customer purchasing behaviour
- Evaluate sales performance across regions

## Dataset

The project uses 5 relational tables (~24K records in total):

| Table | Description |
|---|---|
| `customers` | Customer details and location |
| `products` | Product, category and pricing details |
| `orders` | Order-level information |
| `order_items` | Items within each order |
| `returns` | Returned orders |

## Tools Used

| Tool | Purpose |
|---|---|
| **SQL** | Importing raw data, data quality checks, business analysis queries |
| **Python (Pandas)** | Data cleaning, transformation and analysis |
| **Power BI** | Data modeling, DAX measures, interactive dashboard |

## Project Workflow

1. **SQL:** Imported the raw datasets and ran data quality checks (duplicates, null values, invalid records)
2. **Python:** Cleaned the data using Pandas and exported the cleaned datasets
3. **Power BI:** Imported the cleaned data and created relationships between the tables
4. **DAX:** Built measures for revenue, profit, profit margin, average order value and customer metrics
5. **Dashboard:** Designed a 4-page interactive report

## Data Cleaning Summary

| Table | Raw Rows | Clean Rows | Rows Removed | Missing Values (Before → After) | Cleaning Performed |
|---|---|---|---|---|---|
| customers | 1,500 | 1,500 | 0 | 3 → 0 | 3 null `state` values filled by mapping from `city` |
| orders | 10,001 | 10,000 | 1 | 0 → 0 | 1 duplicate order record removed |
| order_items | 11,924 | 11,922 | 2 | 3 → 3 | 2 rows with `quantity = 0` removed |
| products | 24 | 24 | 0 | 0 → 0 | 4 category strings trimmed and standardised |
| returns | 769 | 769 | 0 | 0 → 0 | No changes needed |
| **Total** | **24,218** | **24,215** | **3** | | |

> **Note:** 3 `discount_pct` values in `order_items` were left as NaN (3 of 11,922 rows).

## Key DAX Measures

```DAX
Total Revenue = SUM(order_items[revenue])
Total Profit = [Total Revenue] - [Total Cost]
Profit Margin % = DIVIDE([Total Profit], [Total Revenue])
Average Order Value = DIVIDE([Total Revenue], DISTINCTCOUNT(orders[order_id]))
```

## Dashboard Pages

### 1. Executive Overview
High-level view of revenue, profit, profit margin, average order value and overall trends.

![Executive Overview](screenshot/executive_overview.png)

### 2. Product Analysis
Identifies the most profitable products and categories, along with return impact.

![Product Analysis](screenshot/product_analysis.png)

### 3. Customer Analysis
Customer purchasing behaviour, repeat customers and customer-level metrics.

![Customer Analysis](screenshot/customer_analysis.png)

### 4. Geography Analysis
Sales and profit performance across regions.

![Geography Analysis](screenshot/geography_analysis.png)

## Key Insights

- **Revenue is heavily concentrated in Electronics.** Electronics generates 68.13% of total revenue (₹74.28M of ₹109.03M), and Laptops alone contribute around ₹39M, roughly 36% of all revenue.
- **High revenue does not mean high margin.** Electronics has the lowest profit margin (21.32%), while Beauty has the highest (56.25%) despite contributing only about 3.5% of revenue. The overall profit margin is 29.33%.
- **Smaller categories are more profitable per rupee.** Fashion (48.19%), Kitchen (46.83%) and Home (42.94%) all earn better margins than Electronics, so there is room to grow them.
- **Revenue peaked in January and dropped sharply by April.** Monthly revenue fell from about ₹11M in January to about ₹8.3M in April (roughly 25%), then stayed between ₹8M and ₹9.5M with small peaks in August and October.
- **Maharashtra is the top market.** It leads in revenue (₹21.48M), orders (2,138), customers (323) and profit (₹6.59M), contributing roughly 20% of total revenue. The top 5 states together generate about 62% of revenue.
- **Customer base is highly loyal.** 99.27% of the 1,500 customers (1,489) are repeat customers, with an average of 6.67 orders per customer.
- **Revenue is spread across many customers.** The top 5 customers each generate ₹343K–₹383K, which is small compared to the total revenue of ₹109.03M, so the business does not depend on a few big buyers.

## Repository Structure

```
ecommerce-sales-profitability-analysis/
│
├── data/
│   ├── raw/                  # Original 5 CSV files
│   └── cleaned_data/         # Cleaned CSV files
├── sql/
│   ├── DATA QUALITY.sql      # Data quality checks on raw data
│   ├── DATA CLEANING.sql     # Cleaning queries
│   ├── SALE_ANALYSIS.sql     # Sales analysis queries
│   └── BUSINESS INSIGHT.sql  # Business insight queries
├── notebook/
│   └── data_analysis.ipynb   # Python cleaning and analysis
├── powerbi/
│   ├── Ecommerc_dashboard.pbix
│   └── img/
├── screenshot/               # Dashboard screenshots
└── README.md
```

## How to Run

1. Clone the repository
   ```bash
   git clone https://github.com/2004aayush/ecommerce-sales-profitability-analysis.git
   ```
2. Run the SQL scripts in the `sql/` folder on the raw data
3. Open `notebook/data_analysis.ipynb` to see the Pandas cleaning and analysis
4. Open `powerbi/Ecommerc_dashboard.pbix` in Power BI Desktop to explore the dashboard

## Author

**Aayush Adey**
GitHub: [2004aayush](https://github.com/2004aayush) | LinkedIn: [Aayush](https://www.linkedin.com/in/aayush-adey/) | Email: (aayushadey2004@gmail.com)
