# Building the report in Power BI Desktop (Windows)
1. Run `python src/run.py`. The four model tables appear in `data/processed/powerbi/`.
2. Get data > Text/CSV, load all four. Check that upc and store_id are whole numbers and dates are dates.
3. Model view: relate fact_sales to dim_store (store_id), dim_product (upc), dim_date (week_end_date). One-to-many, single direction.
4. Add the measures from `measures.dax` and format the percentages.
5. Page 1 "Overview": Revenue, Unit Uplift %, Revenue Change % cards; clustered column by category and promo_type.
6. Page 2 "Products": table of description, discount, Unit Uplift %, Revenue Change %, filtered to Price cut only.
7. Page 3 "Stores": matrix of store_name by promo_type, sliced by segment.
8. Check: with no filters, figures must match `outputs/uplift_by_type.csv` for the same category and type.
9. Save screenshots to `images/`. Do not commit the .pbix with imported data unless the data terms allow it.
