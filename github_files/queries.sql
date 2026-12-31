CREATE OR REPLACE TABLE superstore.dim_customer AS
SELECT DISTINCT `Customer ID` AS customer_id,
  `Customer Name` AS customer_name, Segment AS segment
FROM superstore.raw_sales;

CREATE OR REPLACE TABLE superstore.dim_product AS
SELECT DISTINCT FARM_FINGERPRINT(CONCAT(`Product ID`,'|',
  `Product Name`)) AS product_key, `Product ID` AS product_id,
  `Product Name` AS product_name, Category AS category,
  `Sub-Category` AS sub_category
FROM superstore.raw_sales;

CREATE OR REPLACE TABLE superstore.dim_location AS
SELECT DISTINCT FARM_FINGERPRINT(CONCAT(Country,'|',Region,'|',
  State,'|',City,'|',IFNULL(CAST(`Postal Code` AS STRING),'')))
  AS location_key, Country AS country, Region AS region,
  State AS state, City AS city, `Postal Code` AS postal_code
FROM superstore.raw_sales;

CREATE OR REPLACE TABLE superstore.dim_date AS
SELECT DISTINCT `Order Date` AS order_date,
  EXTRACT(YEAR FROM `Order Date`) AS year,
  EXTRACT(MONTH FROM `Order Date`) AS month,
  FORMAT_DATE('%B', `Order Date`) AS month_name,
  EXTRACT(QUARTER FROM `Order Date`) AS quarter
FROM superstore.raw_sales;

CREATE OR REPLACE TABLE superstore.fact_sales
CLUSTER BY order_date AS
SELECT `Row ID` AS row_id, `Order ID` AS order_id,
  `Order Date` AS order_date, `Ship Date` AS ship_date,
  `Ship Mode` AS ship_mode, `Customer ID` AS customer_id,
  FARM_FINGERPRINT(CONCAT(`Product ID`,'|',`Product Name`))
    AS product_key,
  FARM_FINGERPRINT(CONCAT(Country,'|',Region,'|',State,'|',City,
    '|',IFNULL(CAST(`Postal Code` AS STRING),''))) AS location_key,
  Sales AS sales, Quantity AS quantity,
  Discount AS discount, Profit AS profit
FROM superstore.raw_sales;

CREATE OR REPLACE VIEW superstore.sales_view AS
SELECT f.*, c.customer_name, c.segment, p.product_name,
  p.category, p.sub_category, l.region, l.state, l.city,
  d.year, d.month, d.month_name, d.quarter
FROM superstore.fact_sales f
JOIN superstore.dim_customer c USING (customer_id)
JOIN superstore.dim_product p USING (product_key)
JOIN superstore.dim_location l USING (location_key)
JOIN superstore.dim_date d USING (order_date);

-- A: query on the joined view
SELECT region, SUM(sales) AS total_sales
FROM superstore.sales_view GROUP BY region;

-- Pre-aggregated summary table
CREATE OR REPLACE TABLE superstore.monthly_summary AS
SELECT year, month, region, category,
  SUM(sales) AS sales, SUM(profit) AS profit
FROM superstore.sales_view
GROUP BY year, month, region, category;

-- B: same question on the summary table
SELECT region, SUM(sales) AS total_sales
FROM superstore.monthly_summary GROUP BY region;
