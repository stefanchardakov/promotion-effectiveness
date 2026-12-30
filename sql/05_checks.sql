SELECT 'raw rows'                                   AS check_name, COUNT(*)::DOUBLE AS value FROM raw_sales
UNION ALL SELECT 'fact rows (must equal raw)',       COUNT(*) FROM fact_sales
UNION ALL SELECT 'duplicate store-product-week keys', COUNT(*) FROM
    (SELECT 1 FROM fact_sales GROUP BY store_id, upc, week_end_date HAVING COUNT(*) > 1)
UNION ALL SELECT 'sales rows with unknown store',    COUNT(*) FROM fact_sales f ANTI JOIN dim_store s USING (store_id)
UNION ALL SELECT 'sales rows with unknown product',  COUNT(*) FROM fact_sales f ANTI JOIN dim_product p USING (upc)
UNION ALL SELECT 'stores with conflicting segment',  COUNT(*) FROM dim_store WHERE segment = 'CONFLICTING'
UNION ALL SELECT 'missing shelf price in source',    COUNT(*) FROM raw_sales WHERE price IS NULL
UNION ALL SELECT 'missing base price',               COUNT(*) FROM raw_sales WHERE base_price IS NULL
UNION ALL SELECT 'zero shelf price rows (excluded)',  COUNT(*) FROM fact_sales WHERE promo_type = 'Invalid price'
UNION ALL SELECT 'zero-unit rows',                   COUNT(*) FROM raw_sales WHERE units = 0
UNION ALL SELECT 'rows above 5 units per visit',     COUNT(*) FROM raw_sales WHERE units > 5 * visits
UNION ALL SELECT 'unflagged discount rows',          COUNT(*) FROM fact_sales WHERE promo_type = 'Unflagged discount'
UNION ALL SELECT 'rows with a usable baseline',      COUNT(*) FROM fact_sales WHERE baseline_units IS NOT NULL;
