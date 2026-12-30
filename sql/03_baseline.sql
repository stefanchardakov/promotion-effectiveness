-- Baseline: average units in the NON-PROMOTED weeks of the previous 13 weeks,
-- for the same product in the same store. At least 4 such weeks are required.
-- RANGE with an interval counts calendar weeks, so gaps in the data are safe.
CREATE OR REPLACE TABLE fact_sales AS
WITH windowed AS (
    SELECT *,
           AVG(CASE WHEN promo_type = 'No promotion' THEN units END) OVER w   AS prior_avg,
           COUNT(CASE WHEN promo_type = 'No promotion' THEN units END) OVER w AS prior_weeks
    FROM stg_sales
    WINDOW w AS (
        PARTITION BY store_id, upc ORDER BY week_end_date
        RANGE BETWEEN INTERVAL 91 DAYS PRECEDING AND INTERVAL 7 DAYS PRECEDING
    )
)
SELECT week_end_date, store_id, upc, units, visits, spend, price, base_price, promo_type,
       CASE WHEN base_price > 0 THEN GREATEST(1 - price / base_price, 0) END AS discount_depth,
       CASE WHEN prior_weeks >= 4 AND base_price IS NOT NULL AND promo_type <> 'Invalid price'
            THEN prior_avg END AS baseline_units,
       CASE WHEN prior_weeks >= 4 AND promo_type <> 'Invalid price'
            THEN prior_avg * base_price END AS baseline_revenue
FROM windowed;
