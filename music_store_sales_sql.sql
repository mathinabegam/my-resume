create database music_dataset;
use music_dataset;

##S1. Find total revenue, total invoices, total customers and average order value (AOV)

SELECT ROUND(SUM(Revenue),2) AS total_revenue,
 COUNT(DISTINCT InvoiceID) AS invoices,
 COUNT(DISTINCT CustomerID) AS customers,
 ROUND(SUM(Revenue)*1.0/COUNT(DISTINCT InvoiceID),2) AS aov
FROM music_store_sales_cleaned;
show tables;

##  S2. Revenue by genre with % share of total, highest first.

SELECT Genre, ROUND(SUM(Revenue),2) AS revenue,
 ROUND(100.0*SUM(Revenue)/(SELECT SUM(Revenue) FROM music_store_sales_cleaned),1) AS pct_share
FROM music_store_sales_cleaned GROUP BY Genre ORDER BY revenue DESC;

##S3. Top 10 artists by revenue.

SELECT Artist, ROUND(SUM(Revenue),2) AS revenue, SUM(Quantity) AS units
FROM music_store_sales_cleaned   GROUP BY Artist ORDER BY revenue DESC LIMIT 10;

##S4. Top 10 best-selling tracks by units sold.

SELECT Track, Artist, SUM(Quantity) AS units, ROUND(SUM(Revenue),2) AS revenue
FROM music_store_sales_cleaned GROUP BY TrackID, Track, Artist
ORDER BY units DESC, revenue DESC LIMIT 10;

##S5. Top-earning artist inside each genre (use a window function).

SELECT Genre, Artist, revenue FROM (
 SELECT Genre, Artist, ROUND(SUM(Revenue),2) AS revenue,
 RANK() OVER (PARTITION BY Genre ORDER BY SUM(Revenue) DESC) AS rnk
 FROM music_store_sales_cleaned  GROUP BY Genre, Artist) t
WHERE rnk = 1;

##S6. Monthly revenue trend (year-month).

SELECT Year, Month(InvoiceDate) AS month_no, ROUND(SUM(Revenue),2) AS revenue
FROM music_store_sales_cleaned  GROUP BY Year, Month(invoiceDate) ORDER BY Year, month_no;

##S7. Year-over-year revenue growth % (use LAG).

SELECT Year, ROUND(SUM(Revenue),2) AS revenue,
 ROUND(100.0*(SUM(Revenue)-LAG(SUM(Revenue)) OVER (ORDER BY Year))
 / LAG(SUM(Revenue)) OVER (ORDER BY Year),1) AS yoy_pct
FROM music_store_sales_cleaned GROUP BY Year;

##S8. Cumulative (running total) revenue by month.

WITH m AS (SELECT Month(InvoiceDate) AS ym, SUM(Revenue) AS rev FROM music_store_sales_cleaned GROUP BY 
 ym)
SELECT ym, ROUND(rev,2) AS revenue, ROUND(SUM(rev) OVER (ORDER BY ym),2) AS running_total
FROM m;

##S9. Count one-time customers vs repeat customers (2+ invoices).

SELECT CASE WHEN inv = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
 COUNT(*) AS customers
FROM (SELECT CustomerID, COUNT(DISTINCT InvoiceID) AS inv FROM music_store_sales_cleaned GROUP BY CustomerID) as t
GROUP BY customer_type;

##S10. Top 10 customers by lifetime revenue.

SELECT CustomerID, CustomerName, Country, ROUND(SUM(Revenue),2) AS lifetime_revenue
FROM music_store_sales_cleaned GROUP BY CustomerID, CustomerName, Country
ORDER BY lifetime_revenue DESC LIMIT 10;

##S11. Revenue, invoices and AOV by country (top 10).

SELECT Country, ROUND(SUM(Revenue),2) AS revenue,
 COUNT(DISTINCT InvoiceID) AS invoices,
 ROUND(SUM(Revenue)*1.0/COUNT(DISTINCT InvoiceID),2) AS aov
FROM music_store_sales_cleaned GROUP BY Country ORDER BY revenue DESC LIMIT 10;

##S12. Most popular genre (by revenue) in every country.

SELECT Country, Genre, revenue FROM (
 SELECT Country, Genre, ROUND(SUM(Revenue),2) AS revenue,
 ROW_NUMBER() OVER (PARTITION BY Country ORDER BY SUM(Revenue) DESC) AS rn
 FROM music_store_sales_cleaned GROUP BY Country, Genre) t
WHERE rn = 1;

