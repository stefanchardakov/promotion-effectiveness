-- One row per store, product and week, with a promotion type.
CREATE OR REPLACE TABLE stg_sales AS
WITH typed AS (
    SELECT CAST(week_end_date AS DATE) AS week_end_date,
           store_num AS store_id,
           upc, units, visits, spend, base_price, feature, display, tpr_only,
           COALESCE(price, spend / NULLIF(units, 0)) AS price
    FROM raw_sales
)
SELECT *,
       CASE
           -- A zero price is a recording error, not a 100% discount.
           WHEN price <= 0 THEN 'Invalid price'
           WHEN feature = 1 AND display = 1 THEN 'Feature + display'
           WHEN feature = 1 THEN 'Feature only'
           WHEN display = 1 THEN 'Display only'
           WHEN tpr_only = 1 THEN 'Price cut only'
           -- Cheaper than base price by over 5% but no promotion flag recorded.
           WHEN price < 0.95 * base_price THEN 'Unflagged discount'
           ELSE 'No promotion'
       END AS promo_type
FROM typed;
