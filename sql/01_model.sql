-- Dimension tables. Inputs: raw_sales, raw_stores, raw_products.

-- Two stores appear twice with different value segments. Keep one row per store
-- and label the segment CONFLICTING rather than guessing which is right.
CREATE OR REPLACE TABLE dim_store AS
SELECT store_id,
       MIN(store_name)              AS store_name,
       MIN(address_state_prov_code) AS state,
       CASE WHEN COUNT(DISTINCT seg_value_name) > 1 THEN 'CONFLICTING'
            ELSE MIN(seg_value_name) END AS segment,
       MIN(sales_area_size_num)     AS sales_area_sqft
FROM raw_stores
GROUP BY store_id;

CREATE OR REPLACE TABLE dim_product AS
SELECT upc, description, manufacturer, category, sub_category, product_size
FROM raw_products;

CREATE OR REPLACE TABLE dim_date AS
SELECT DISTINCT CAST(week_end_date AS DATE) AS week_end_date,
       YEAR(CAST(week_end_date AS DATE))    AS year,
       MONTH(CAST(week_end_date AS DATE))   AS month
FROM raw_sales;
