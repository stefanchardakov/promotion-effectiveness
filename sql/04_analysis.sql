-- Every uplift is a ratio of totals: SUM(actual) / SUM(baseline) - 1.
-- It is not an average of weekly percentages, which small stores would distort.

CREATE OR REPLACE VIEW comparable AS
SELECT f.*, p.category, p.description, p.manufacturer, p.product_size, s.segment, s.store_name
FROM fact_sales f
JOIN dim_product p USING (upc)
JOIN dim_store s USING (store_id)
WHERE f.baseline_units IS NOT NULL;

CREATE OR REPLACE TABLE uplift_by_type AS
SELECT category, promo_type,
       COUNT(*)                                        AS store_weeks,
       AVG(discount_depth)                             AS avg_discount,
       SUM(units) / SUM(baseline_units) - 1            AS unit_uplift,
       SUM(spend) / SUM(baseline_revenue) - 1          AS revenue_change,
       SUM(spend) - SUM(baseline_revenue)              AS incremental_revenue
FROM comparable
GROUP BY category, promo_type;

CREATE OR REPLACE TABLE price_cut_by_product AS
SELECT category, description, product_size, upc,
       COUNT(*)                               AS store_weeks,
       AVG(discount_depth)                    AS avg_discount,
       SUM(units) / SUM(baseline_units) - 1   AS unit_uplift,
       SUM(spend) / SUM(baseline_revenue) - 1 AS revenue_change
FROM comparable
WHERE promo_type = 'Price cut only'
GROUP BY category, description, product_size, upc
HAVING COUNT(*) >= 100;

CREATE OR REPLACE TABLE uplift_by_depth AS
SELECT category,
       CASE WHEN discount_depth < 0.10 THEN '1) under 10%'
            WHEN discount_depth < 0.20 THEN '2) 10-19%'
            WHEN discount_depth < 0.30 THEN '3) 20-29%'
            ELSE '4) 30% or more' END         AS discount_band,
       COUNT(*)                               AS store_weeks,
       SUM(units) / SUM(baseline_units) - 1   AS unit_uplift,
       SUM(spend) / SUM(baseline_revenue) - 1 AS revenue_change
FROM comparable
WHERE promo_type = 'Price cut only'
GROUP BY category, discount_band;

-- Store comparison adjusted for mix: what each store sold on promotion against
-- what it would have sold at the chain-wide uplift for the same products and types.
CREATE OR REPLACE TABLE store_index AS
WITH chain AS (
    SELECT upc, promo_type, SUM(units) / SUM(baseline_units) AS multiplier
    FROM comparable
    WHERE promo_type NOT IN ('No promotion', 'Unflagged discount')
    GROUP BY upc, promo_type
),
store AS (
    SELECT c.store_id, c.store_name, c.segment,
           COUNT(*) AS store_weeks,
           SUM(c.units) / SUM(c.baseline_units * chain.multiplier) AS response_index
    FROM comparable c
    JOIN chain USING (upc, promo_type)
    GROUP BY c.store_id, c.store_name, c.segment
)
SELECT *,
       RANK() OVER (PARTITION BY segment ORDER BY response_index DESC) AS rank_in_segment
FROM store;
