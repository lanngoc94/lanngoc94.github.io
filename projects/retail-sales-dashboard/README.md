# Retail Sales Performance Dashboard

**Tools:** SQL, Power BI, Power Query, DAX
**Case study:** [lanngoc94.github.io/retail-sales.html](https://lanngoc94.github.io/retail-sales.html)

## Business question

A multi-store retailer with five London stores and five product categories needs one view of sales against the previous year: where growth is coming from, and where it is slipping.

## Key findings

- **Overall growth:** total sales reached £143.43K (+7.7% year on year), driven by more transactions (596, +9.8%) rather than bigger baskets, as average spend per transaction dipped 1.8% to £240.65.
- **Stores:** every store grew, led by City of London (+23.6%) and Carnaby Street (+17.8%). Regent Street handles the most transactions but grew the least (+3.4%) at below-average spend.
- **Categories:** Home is about 50% of sales in every store. Accessories (+31.8%) and Home (+21.5%) grew strongly, while Womenswear (−33.2%), Footwear (−13.6%) and Menswear (−11.8%) declined.

## Longer-term view (from the SQL analysis)

The [SQL sales analysis](../sql-sales-analysis) covers the full history of the same data (2006 to 2025) and adds:

- **Regent Street's lead is long-standing:** 40.4% of all sales since 2006, and the top store in 207 of the 221 months with data (94%).
- **Footfall, not basket size:** average spend is £249 to £256 in every store, so the gap comes from transaction volume.
- **2025 trend:** the 3-month moving average rose from £10.6K in January to about £12.8K by August; December was the weakest month (£9.9K).
- **Data quality:** 7 blank store names, 2 misspelt store names, 7 transactions from a customer missing from the customer table, 4 future-dated rows, and no data from June 2022 to December 2023.

**Recommendation:** prioritise recovering Womenswear, which has the highest average transaction value (£256), and use Regent Street's footfall to raise basket size by cross-selling Home and Accessories.

The same data is cleaned and analysed in code in the [SQL sales analysis](../sql-sales-analysis) project.

## Dashboard

![Retail sales performance dashboard](images/sales_dashboard.png)

## How it was built

- **Power Query:** cleaned and shaped the raw sales data for modelling.
- **DAX:** year-on-year growth measures, average sales per store and per transaction, KPI cards with monthly trend lines.
- **Power BI:** year, month and store slicers, a bubble chart with average reference lines, a dual-axis combo chart and a colour-scaled category share matrix.

## Files

| File | Contents |
|---|---|
| `images/sales_dashboard.png` | Dashboard screenshot |

---
Independent project. Lan Ngoc Mau · [Portfolio](https://lanngoc94.github.io) · [LinkedIn](https://www.linkedin.com/in/lan-ngoc-mau-a2000316b/)
