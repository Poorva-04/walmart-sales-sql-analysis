# Walmart Sales Analysis Using SQL

> End-to-end SQL project: raw sales data → cleaned MySQL table → business insights → interactive dashboard → presentation.

**[View the live interactive dashboard](https://poorva-04.github.io/walmart-sales-sql-analysis/dashboard/)**

![Walmart Dashboard](dashboard/walmart_static_dashboard.png)

---

## Table of contents

1. [Project overview](#1-project-overview)
2. [Business problem](#2-business-problem)
3. [Dataset](#3-dataset)
4. [Tools and skills](#4-tools-and-skills)
5. [Data cleaning and feature engineering](#5-data-cleaning-and-feature-engineering)
6. [Business questions answered](#6-business-questions-answered)
7. [Key findings](#7-key-findings)
8. [Top 3 insights](#8-top-3-insights)
9. [Recommendations](#9-recommendations)
10. [Dashboard](#10-dashboard)
11. [Repository structure](#11-repository-structure)
12. [How to run this project](#12-how-to-run-this-project)
13. [Author](#13-author)

---

## 1. Project overview

This project analyses 1,000 Walmart sales invoices from three branches using MySQL. I loaded the raw data, cleaned and enriched it, then wrote SQL queries to answer questions about products, branches, customers and time patterns. The results are presented in an interactive dashboard and a PowerPoint deck.

| Metric | Value |
|---|---|
| Invoices analysed | 1,000 |
| Total revenue (incl. VAT) | $322,967 |
| Gross income | $15,379 |
| Average basket | $323 |
| Units sold | 5,510 |
| Average customer rating | 6.97 / 10 |
| Gross margin on COGS | 4.76% |
| Period covered | 1 Jan 2019 to 30 Mar 2019 |

## 2. Business problem

Walmart operates three branches and sells six product lines. Management wants to know:

- Which product lines and branches drive revenue and profit?
- How do customer types, genders and payment methods behave?
- When are customers buying, and when is the store quiet?
- Where are the opportunities to grow?

## 3. Dataset

One table, `sales`, with `invoice_id` as the primary key.

| Column | Type | Description |
|---|---|---|
| invoice_id | VARCHAR(50) | Unique invoice number (primary key) |
| branch | VARCHAR(10) | Branch code: A, B or C |
| city | VARCHAR(50) | Yangon (A), Mandalay (B), Naypyitaw (C) |
| customer_type | VARCHAR(50) | Member or Normal |
| gender | VARCHAR(10) | Female or Male |
| product_line | VARCHAR(100) | One of 6 product categories |
| unit_price | DECIMAL(10,2) | Price per unit |
| quantity | INT | Units bought |
| vat | DECIMAL(6,4) | 5% tax on the invoice |
| total | DECIMAL(12,4) | Invoice total including VAT |
| date | DATETIME | Transaction date |
| time | TIME | Transaction time |
| payment | VARCHAR(15) | Cash, Credit card or Ewallet |
| cogs | DECIMAL(10,2) | Cost of goods sold |
| gross_margin_pct | DECIMAL(11,9) | Gross margin percentage |
| gross_income | DECIMAL(10,4) | Profit on the invoice |
| rating | DECIMAL(2,1) | Customer rating, 1 to 10 |

**Files in this repo**
- `data/Walmart Sales Data.csv.xlsx`: the raw dataset in Excel format
- `data/Walmart_Cleaned.csv`: the cleaned dataset after the SQL steps below

## 4. Tools and skills

- **MySQL**: database, table creation, data loading, analysis
- **SQL techniques**: aggregations (`SUM`, `COUNT`, `AVG`, `ROUND`), `GROUP BY`, `CASE`, subqueries, CTEs, `CROSS JOIN`, window functions (`RANK`, `DENSE_RANK`, `ROW_NUMBER`, running `SUM() OVER`), date functions (`STR_TO_DATE`, `DAYNAME`, `MONTHNAME`)
- **Excel / CSV**: raw and cleaned data
- **HTML, JavaScript and Chart.js**: interactive dashboard
- **Python / Matplotlib**: static dashboard image
- **PowerPoint**: project presentation

## 5. Data cleaning and feature engineering

**Cleaning**
- Created the `sales` table with typed columns and `NOT NULL` constraints.
- Loaded the CSV with `LOAD DATA LOCAL INFILE`.
- Converted time from text such as `13.08.00` into a proper `TIME` value with `STR_TO_DATE(@time, '%H.%i.%s')`.
- Renamed raw columns to snake_case (`Tax 5%` became `vat`, `gross margin percentage` became `gross_margin_pct`).

**New columns added with SQL**

| Column | How it was built |
|---|---|
| `Time_Of_Day` | `CASE` on time: Morning (before 12:00), Afternoon (before 17:00), Evening (after) |
| `Day_Name` | `DAYNAME(date)` |
| `Month_Name` | `MONTHNAME(date)` |
| `product_category` | Good or Bad, based on whether an invoice total is above the average |

**Integrity checks on the cleaned data**
- 1,000 rows in both raw and cleaned files
- 0 null values, 0 duplicate invoices
- `total = cogs + vat` on all 1,000 rows
- Total revenue matches the raw file ($322,966.75)

## 6. Business questions answered

The full set of queries is in [`sql/WalmartSales.sql`](sql/WalmartSales.sql).

**General and product analysis**
- How many cities and product lines are there? What is the most common payment method?
- Which product line sells the most units? Which earns the most revenue? Which pays the most VAT?
- What is revenue by month, and which month had the highest COGS?
- Which branches sold more than the average quantity?
- What is the average rating of each product line?

**Sales analysis**
- How many sales happen per weekday and time of day?
- Which customer type generates the highest revenue and pays the most VAT?
- What is the revenue difference between weekdays and weekends?
- What is the cumulative revenue over time?

**Customer analysis**
- Which customer type is most common, and which has the highest average transaction value?
- What is the gender split overall and per branch?
- Which time of day and weekday get the best ratings?

**Advanced analysis**
- Revenue contribution of each product line and each branch
- Product-line ranking within each city (`DENSE_RANK`)
- Top 2 product lines by gross income per branch
- Share of each product line within each branch's revenue
- Best payment method by average transaction value for each customer type

## 7. Key findings

### Revenue by product line

| Product line | Revenue | Share |
|---|---|---|
| Food and beverages | $56,145 | 17.4% |
| Sports and travel | $55,123 | 17.1% |
| Electronic accessories | $54,338 | 16.8% |
| Fashion accessories | $54,306 | 16.8% |
| Home and lifestyle | $53,862 | 16.7% |
| Health and beauty | $49,194 | 15.2% |

Electronic accessories sells the most units (971), even though Food and beverages earns the most revenue.

### Revenue by branch

| Branch | City | Revenue | Share |
|---|---|---|---|
| A | Yangon | $106,200 | 32.9% |
| B | Mandalay | $106,198 | 32.9% |
| C | Naypyitaw | $110,569 | 34.2% |

### Customers and payments

| Customer type | Invoices | Revenue | Avg invoice |
|---|---|---|---|
| Member | 501 | $164,223 | $327.79 |
| Normal | 499 | $158,743 | $318.12 |

- Gender split by revenue: Female 52.0%, Male 48.0%
- Payments: Ewallet 345 invoices, Cash 344, Credit card 311

### Time patterns

- **Monthly revenue:** January $116,292, March $109,456, February $97,219
- **Best day:** Saturday ($56,121). Weakest day: Monday ($37,899)
- **Weekday vs weekend revenue:** $222,388 vs $100,579
- **Time of day:** Afternoon 454 invoices, Evening 355, Morning 191
- **Busiest hour:** 19:00 with 113 invoices
- **Busiest date:** 7 February 2019 with 20 invoices

## 8. Top 3 insights

### Insight 1: Food and beverages leads revenue

Food and beverages earns $56,145, or 17.4% of revenue. The top five lines are tightly grouped (16.7% to 17.4%), while Health and beauty trails at 15.2%. That gap makes it the best candidate for promotion.

```sql
WITH product_revenue AS (
  SELECT product_line, SUM(total) AS total_revenue
  FROM sales GROUP BY product_line
),
overall_revenue AS (
  SELECT SUM(total) AS revenue FROM sales
)
SELECT p.product_line, p.total_revenue,
  ROUND((p.total_revenue / o.revenue) * 100, 2) AS revenue_percentage
FROM product_revenue p
CROSS JOIN overall_revenue o
ORDER BY revenue_percentage DESC;
```

### Insight 2: Naypyitaw is the top branch

Naypyitaw earns $110,569, which is $4,370 more than Yangon. It also has the highest average gross income per invoice ($16.05 vs $14.87 for Yangon and $15.23 for Mandalay).

```sql
WITH branch_revenue AS (
  SELECT branch, SUM(total) AS total_revenue
  FROM sales GROUP BY branch
),
overall_revenue AS (SELECT SUM(total) AS revenue FROM sales)
SELECT b.branch, b.total_revenue,
  ROUND((b.total_revenue / o.revenue) * 100, 2) AS pct
FROM branch_revenue b CROSS JOIN overall_revenue o;

SELECT branch, ROUND(AVG(gross_income), 2) AS avg_gross_income
FROM sales GROUP BY branch
ORDER BY avg_gross_income DESC;
```

### Insight 3: Saturday and the afternoon drive demand

Saturday brings in $56,121 and Monday only $37,899. The afternoon holds 454 of the 1,000 invoices, and 19:00 is the single busiest hour.

```sql
SELECT Day_Name, ROUND(SUM(total), 2) AS revenue,
  COUNT(invoice_id) AS no_of_sales
FROM sales GROUP BY Day_Name
ORDER BY revenue DESC;

SELECT Time_Of_Day, COUNT(invoice_id) AS no_of_sales
FROM sales GROUP BY Time_Of_Day
ORDER BY no_of_sales DESC;

SELECT HOUR(time) AS hr, COUNT(*) AS invoices
FROM sales GROUP BY hr ORDER BY invoices DESC LIMIT 1;
```

## 9. Recommendations

1. **Lift Health and beauty.** It has the lowest revenue share (15.2%). Try bundling it with Food and beverages, the top seller.
2. **Copy what works in Naypyitaw.** It leads on revenue and profit per invoice, so its practices are worth sharing with Yangon and Mandalay.
3. **Plan around the weekly rhythm.** Staff up for Saturdays and the 19:00 peak, and run promotions on Mondays, the weakest day.
4. **Grow basket size, not just footfall.** Gross margin is a flat 4.76% on every invoice, so profit can only grow through volume and bigger baskets.

## 10. Dashboard

The dashboard is a single HTML page with no installation needed.

**[Open the live dashboard](https://poorva-04.github.io/walmart-sales-sql-analysis/dashboard/)**

Features:
- Filters for branch, product line, customer type, gender, payment method and month
- Cross-filtering: clicking a chart element filters every other chart
- KPI cards that update with every filter
- An insight panel that rewrites its findings for the current selection (rule-based, not a language model)
- Charts: cumulative revenue, branch share, product-line revenue, monthly revenue, weekday by hour heatmap, gender by branch, ratings, payment mix, basket size by customer type, and a basket-vs-rating scatter
- A data lineage tab showing the raw-to-cleaned transformation and integrity checks

A static one-page version is in `dashboard/walmart_static_dashboard.png`.

## 11. Repository structure

```
walmart-sales-sql-analysis/
├── README.md
├── data/
│   ├── Walmart Sales Data.csv.xlsx       # raw dataset
│   └── Walmart_Cleaned.csv               # cleaned dataset
├── sql/
│   └── WalmartSales.sql                  # table creation, cleaning, analysis
├── dashboard/
│   ├── index.html                        # interactive dashboard
│   └── walmart_static_dashboard.png      # static dashboard image
└── presentation/
    └── Walmart_SQL_Insights.pptx         # project presentation
```

## 12. How to run this project

1. Install **MySQL** and MySQL Workbench.
2. Save the raw data as a CSV file, for example `Walmart Sales Data.csv`.
3. Open `sql/WalmartSales.sql` in Workbench.
4. In the `LOAD DATA LOCAL INFILE` line, replace `path/to/Walmart Sales Data.csv` with the real path to your CSV.
5. Run the script from the top. It creates the database and table, loads the data, adds the new columns, and then runs the analysis queries.
6. To view the dashboard, open `dashboard/index.html` in any browser, or use the live link above.

If MySQL blocks the load, enable local infile with `SET GLOBAL local_infile = 1;`.

## 13. Author

**Poorva**
Data Analyst | SQL | Dashboards

- GitHub: [Poorva-04](https://github.com/Poorva-04)
- LinkedIn: *add your LinkedIn profile link here*

If you found this project useful, please give it a star.
