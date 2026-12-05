# Sales Data Cleaning & Analysis in SQL

**Tools:** SQL, PostgreSQL, pgAdmin
**Case study:** [lanngoc94.github.io/sql-sales-analysis.html](https://lanngoc94.github.io/sql-sales-analysis.html)

## Business question

Can the raw sales data of a five-store London retailer be trusted, and what really drives the differences in sales between stores and product categories?

The data sits in four related tables (stores, products, customers and 10,000 transactions). I loaded them into PostgreSQL, profiled and cleaned the data without deleting any rows, proved nothing was lost, and answered nine business questions, from simple totals to rankings, running totals and moving averages. The same data feeds my [Power BI retail dashboard](../retail-sales-dashboard); this project rebuilds the cleaning and analysis in code.

## Data quality issues found and fixed

| Issue | Scale | How it was handled |
|---|---|---|
| Blank store names | 7 rows | Labelled "Unknown" and left out of store rankings |
| Misspelt store names | 2 stores | `Store_OxfortStreet` and `Store_Cityoflondon` corrected with `CASE` |
| Customer missing from customer table | 7 rows | Customer 500 found with `NOT IN`; rows kept |
| Future-dated transactions | 4 rows | Kept in the table, filtered out of the analysis (2006 to 2025 only) |
| UK dates stored as text | All rows | Converted with `TO_DATE(..., 'DD/MM/YYYY')` |
| Duplicate transaction IDs | None | Checked with `GROUP BY ... HAVING COUNT(*) > 1` |

After cleaning, the clean table has the same 10,000 rows and the same total value as the raw table.

## Key findings

- **Growth in 2025:** sales rose 7.8% to £143.5K (from £133.1K), driven by more transactions (597 vs 543), while average spend per transaction dipped from £245.15 to £240.39.
- **One store dominates:** Regent Street brings in 40.4% of all sales from 2006 to 2025, twice as much as Oxford Street (20.1%), and is the top store in 207 of the 221 months with data (94%).
- **Volume, not basket size:** average spend is £249 to £256 in every store and £250 to £253 in every category, so the gap between stores comes from how many transactions they make.
- **Category mix:** Home makes up 4,650 transactions, almost half of the total. Accessories (+31.8%) and Home (+21.5%) produced all of the 2025 growth, while Womenswear (−32.7%), Footwear (−13.6%) and Menswear (−11.8%) fell.
- **2025 trend:** the 3-month moving average rose from £10.6K in January to about £12.8K by August. August was the best month (£14.1K) and December the weakest (£9.9K).

## Recommendations

1. Raise basket size at Regent Street, which has the most transactions but grew the least.
2. Recover Womenswear, the biggest fall of any category (−32.7%).
3. Protect Home and build on Accessories, which produced all of the 2025 growth.
4. Check December's data is complete before acting on the dip.
5. Fix data capture at the source: mandatory store name at the till, add customer 500 to the customer table, block future dates.

## Example query

![Share of total sales by store](images/store-share-query.png)

## SQL techniques used

- **Profiling:** `COUNT`, `GROUP BY ... HAVING`, `NOT IN` subquery for orphan IDs
- **Cleaning:** `CREATE TABLE ... AS`, `CASE`, `LEFT JOIN`, `TO_DATE`, `EXTRACT`
- **Analysis:** conditional aggregation (`SUM(CASE WHEN ...)`), `NULLIF` for safe percentages
- **CTEs and window functions:** `RANK`, `DENSE_RANK`, `SUM() OVER ()` for share of total, running totals, 3-month moving average with `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`

## Limitations

- No transactions from June 2022 to December 2023, so year-on-year growth compares 2025 with 2024 only.
- Figures differ slightly from the Power BI dashboard, which used a separate Power Query cleaning of the same data.

## Files

| File | Contents |
|---|---|
| `sales_performance.sql` | Full script: tables, import checks, cleaning, validation and 9 business questions, with findings as comments |
| `images/store-share-query.png` | Example query and result |
| `data/*.csv` | Retail Dataset: stores (5), products (50), customers (20), transactions (10,000) |

## Data

Retail Dataset: four CSV files in [`data/`](data) (stores, products, customers and transactions). To rerun, create the tables in Step 1 of the script and import each file in pgAdmin (Import/Export Data, Header on).

---
Independent project. Lan Ngoc Mau · [Portfolio](https://lanngoc94.github.io) · [LinkedIn](https://www.linkedin.com/in/lan-ngoc-mau-a2000316b/)
