/* =====================================================================
   SALES PERFORMANCE PROJECT - SIMPLE SQL VERSION (PostgreSQL)
   Author: Lan Ngoc Mau

   Five steps, plain SQL only:
     1. Create the tables
     2. Import the CSV files
     3. Check the data (find the problems)
     4. Build ONE clean table
     5. Answer the business questions

   How to run: pgAdmin > your database > Query Tool.
   Highlight one block at a time and press F5.

   Before you start, in Excel: save each sheet as CSV UTF-8 (stores,
   products, customers, transactions). UK dates like 21/06/2005 load as
   text and are converted to real dates with TO_DATE in Step 4.
   ===================================================================== */


/* ---------------------------------------------------------------------
   STEP 1. CREATE THE TABLES
   Column order must match the CSV files.
   --------------------------------------------------------------------- */

-- Run Step 1 ONCE only. Running it again deletes the tables and anything
-- you imported. To start over, remove the "--" on the next line and run it:
-- DROP TABLE IF EXISTS sales_clean, transactions, customers, products, stores;

CREATE TABLE stores (
    store_id    INTEGER,
    store_name  TEXT
);

CREATE TABLE products (
    product_id        INTEGER,
    product_name      TEXT,
    product_category  TEXT
);

CREATE TABLE customers (
    customer_id  INTEGER,      -- called "UI" in the Excel file
    first_name   TEXT,
    last_name    TEXT,
    full_name    TEXT,
    email        TEXT,
    birth_date   TEXT,         -- UK date text, e.g. 21/06/2005
    age          INTEGER
);

CREATE TABLE transactions (
    transaction_id    INTEGER,
    customer_id       INTEGER,
    product_id        INTEGER,
    store_name        TEXT,
    transaction_date  TEXT,     -- UK date text, converted in Step 4
    value_gbp         NUMERIC(10,2)
);


/* ---------------------------------------------------------------------
   STEP 2. IMPORT THE CSV FILES
   In pgAdmin: right-click each table > Import/Export Data > Import >
   choose the CSV > Options: Header ON, Delimiter "," > OK.
   Then check the row counts. Expect 5 / 50 / 20 / 10,000.
   --------------------------------------------------------------------- */
SELECT COUNT(*) FROM stores;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM transactions;


/* ---------------------------------------------------------------------
   STEP 3. CHECK THE DATA (find the problems before fixing them)
   --------------------------------------------------------------------- */

-- 3a. Blank store names. Expect 7.
SELECT COUNT(*) AS blank_store_names
FROM transactions
WHERE store_name IS NULL OR store_name = '';

-- 3b. Duplicate transaction IDs. Expect no rows.
SELECT transaction_id, COUNT(*)
FROM transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- 3c. Store name spellings. Look for Store_OxfortStreet and Store_Cityoflondon.
SELECT store_name, COUNT(*)
FROM transactions
GROUP BY store_name
ORDER BY store_name;

-- 3d. Customers in transactions but missing from the customers table.
--     Expect customer 500, 7 rows.
SELECT customer_id, COUNT(*)
FROM transactions
WHERE customer_id NOT IN (SELECT customer_id FROM customers)
GROUP BY customer_id;

-- 3e. First and last date. Expect 2006 to January 2027 (4 future rows).
SELECT MIN(TO_DATE(transaction_date, 'DD/MM/YYYY')) AS first_date,
       MAX(TO_DATE(transaction_date, 'DD/MM/YYYY')) AS last_date
FROM transactions;


/* ---------------------------------------------------------------------
   STEP 4. BUILD ONE CLEAN TABLE
   Fixes: store spellings, blank stores -> 'Unknown'.
   Adds: product category, year and month.
   Nothing is deleted. Rows after 2025 are kept but left out in Step 5.
   --------------------------------------------------------------------- */

DROP TABLE IF EXISTS sales_clean;

CREATE TABLE sales_clean AS
SELECT
    t.transaction_id,
    t.customer_id,
    TO_DATE(t.transaction_date, 'DD/MM/YYYY')                      AS transaction_date,
    EXTRACT(YEAR  FROM TO_DATE(t.transaction_date, 'DD/MM/YYYY')) AS sales_year,
    EXTRACT(MONTH FROM TO_DATE(t.transaction_date, 'DD/MM/YYYY')) AS sales_month,
    CASE
        WHEN t.store_name IS NULL OR t.store_name = '' THEN 'Unknown'
        WHEN t.store_name = 'Store_OxfortStreet'       THEN 'Store_OxfordStreet'
        WHEN t.store_name = 'Store_Cityoflondon'       THEN 'Store_CityofLondon'
        ELSE t.store_name
    END AS store_name,
    p.product_category,
    t.value_gbp
FROM public.transactions t
LEFT JOIN public.products p ON p.product_id = t.product_id;


-- 4a. Check nothing was lost: same rows and same total as the original.
SELECT COUNT(*), SUM(value_gbp) FROM transactions;
SELECT COUNT(*), SUM(value_gbp) FROM sales_clean;

-- 4b. Store names are now correct.
SELECT store_name, COUNT(*)
FROM sales_clean
GROUP BY store_name
ORDER BY store_name;


/* ---------------------------------------------------------------------
   STEP 5. BUSINESS QUESTIONS (one query per dashboard visual)
   All use 2006 to 2025: WHERE sales_year <= 2025
   --------------------------------------------------------------------- */

-- Q1a. How are we doing overall?
SELECT
    SUM(value_gbp)            AS total_sales,
    COUNT(*)                  AS transactions,
    ROUND(AVG(value_gbp), 2)  AS avg_sale
FROM sales_clean
WHERE sales_year <= 2025;

-- Q1b. How does 2025 compare with 2024?
SELECT
    sales_year,
    SUM(value_gbp)            AS total_sales,
    COUNT(*)                  AS transactions,
    ROUND(AVG(value_gbp), 2)  AS avg_sale
FROM sales_clean
WHERE sales_year IN (2024, 2025)
GROUP BY sales_year
ORDER BY sales_year;

-- In general, Total sales values of 2025 was larger than 2024 (143510.59 vs 133114.03)
-- more transaction in 2025 (597 vs 543)
-- while average sales per transaction in 2024 was slightly higher (245.15 vs 240.39)


-- Q2. How do sales move month by month, and which store leads?

SELECT sales_year, sales_month, store_name,
       SUM(value_gbp) AS total_sales,
       RANK() OVER (PARTITION BY sales_year, sales_month
                    ORDER BY SUM(value_gbp) DESC) AS store_rank
FROM sales_clean
WHERE sales_year <= 2025 AND store_name <> 'Unknown'
GROUP BY sales_year, sales_month, store_name
ORDER BY sales_year, sales_month, store_rank;

-- Monthly ranking feeds the line chart; see Q8 for how often each store leads.


-- Q3. What share of total sales (2006-2025) does each store bring in?

SELECT store_name,
       SUM(value_gbp) as total_sales,
       ROUND(100.0 * SUM(value_gbp) / SUM(SUM(value_gbp)) OVER (), 1) AS pct_of_total
FROM sales_clean
WHERE sales_year <= 2025 AND store_name <> 'Unknown'
GROUP BY store_name
ORDER BY pct_of_total DESC;

-- Regent Street accounts for 40.4% in total sales of the company, which is twice as much as the 2nd store Oxford Street.
-- The other 3 stores each bring in between 10% and 16%.

-- Q4. Which stores grew or shrank compared with the year before?
--     2025 vs 2024, side by side.
SELECT store_name,
       sales_2024, 
	   sales_2025,
	   ROUND(100.0 * (sales_2025 - sales_2024) / NULLIF(sales_2024, 0), 1) AS growth_pct
FROM ( SELECT store_name,
       SUM(CASE WHEN sales_year = 2024 THEN value_gbp ELSE 0 END) AS sales_2024,
	   SUM(CASE WHEN sales_year = 2025 THEN value_gbp ELSE 0 END) AS sales_2025
FROM sales_clean
WHERE store_name <> 'Unknown'
GROUP BY store_name) as yearly
ORDER BY growth_pct DESC;

-- All stores show growth from 2024 to 2025, with City of London stores being the highest growth 
-- and Regent Street being the least. 

-- Q5. Do the busiest stores also have the highest spend per transaction?

SELECT store_name, 
       COUNT(*) as number_of_transactions,
	   ROUND(AVG(value_gbp), 2) as average_spend_per_transaction
FROM sales_clean
WHERE sales_year <= 2025
GROUP BY store_name
ORDER BY number_of_transactions DESC;

-- Customers spend about the same per transaction in every store, between £249 and £256.
-- Regent Street has 4,070 transactions, twice as many as Oxford Street and four times as many as Carnaby Street, 
-- while the busiest stores don't have the highest average spend.

-- Q6. Which categories sell most often, and which earn most per transaction?

SELECT product_category, 
       COUNT(*) as number_of_transactions,
	   ROUND(AVG(value_gbp), 2) as average_spend_per_transactions
FROM sales_clean
WHERE sales_year <= 2025
GROUP BY product_category
ORDER BY number_of_transactions DESC;

-- Average spend is almost the same across different product categories.
-- Home dominates at 4650 transactions, almost half of all transactions 
-- and more than twice as many as Accessories.
-- Footwear and Womenswear saw the smallest number of sales with under 1,000 each.


-- Q7. Which categories grew or shrank compared with the year before?
SELECT sales_2024, sales_2025, product_category,
       ROUND( 100.0 * (sales_2025 - sales_2024)/ NULLIF (sales_2024, 0), 2) as pct_change
FROM (SELECT product_category,
       SUM( CASE WHEN sales_year = 2024 THEN value_gbp ELSE 0 END) AS sales_2024,
	   SUM( CASE WHEN sales_year = 2025 THEN value_gbp ELSE 0 END) AS sales_2025
FROM sales_clean
WHERE sales_year IN (2024, 2025)
GROUP BY product_category) AS yearly
ORDER BY pct_change DESC;

-- Total sales grew about 8% in 2025, from £133K to £144K, 
-- and all of that growth came from Accessories (+31.8%) and Home (+21.5%)
-- The clothing and footwear categories all fell, with Womenswear dropping the most at -32.7%.

-- Q8. Which store is number 1 most often, month by month? (CTE + DENSE_RANK)

WITH sales_per_store as (
     SELECT store_name, sales_month, sales_year,
	       SUM(value_gbp) as total_sales,
		   DENSE_RANK() OVER (PARTITION BY sales_year, sales_month ORDER BY SUM(value_gbp) DESC) as rank
	 FROM sales_clean
	 WHERE sales_year <= 2025 AND store_name <> 'Unknown'
	 GROUP BY store_name, sales_month, sales_year
)

SELECT store_name, count(rank) as top_sales_appearance
FROM sales_per_store
WHERE rank = 1
GROUP BY store_name
ORDER BY top_sales_appearance DESC;


-- RE-RUN with the new WHERE line and update these figures.
-- Earlier run (without the filter, so it included 2026-27 and 'Unknown'):
-- Regent Street was the top store in 208 of 223 monthly rankings (93%),
-- showing a consistent lead


-- Q9. How did sales build up through 2025, and what's the trend? (CTE + running total + moving average)

WITH monthly AS (
    SELECT sales_month, SUM(value_gbp) AS sales
    FROM sales_clean
    WHERE sales_year = 2025
    GROUP BY sales_month
)
SELECT sales_month,
       sales,
       SUM(sales) OVER (ORDER BY sales_month) AS running_total,
       ROUND(AVG(sales) OVER (ORDER BY sales_month
                              ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3m
FROM monthly
ORDER BY sales_month;

-- Sales in 2025 built steadily to £143.5K, 
-- and the 3-month average rose from £10.6K in January to around £12.8K by August, 
-- before dips in September and December pulled it back slightly
-- August was the best month (£14.1K) and December the weakest (£9.9K).

/* End of script */
