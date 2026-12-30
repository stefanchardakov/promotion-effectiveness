# Data dictionary (model tables)

## fact_sales (one row per store, product and week)
| Column | Meaning |
| --- | --- |
| week_end_date | Week ending date |
| store_id, upc | Keys to dim_store and dim_product |
| units | Units sold |
| visits | Baskets containing the product |
| spend | Sales value, dollars |
| price / base_price | Shelf price / normal price |
| promo_type | No promotion, Price cut only, Display only, Feature only, Feature + display, Invalid price, Unflagged discount |
| discount_depth | 1 - price / base_price, never below 0 |
| baseline_units | Expected units without promotion; empty when fewer than 4 prior weeks |
| baseline_revenue | baseline_units x base_price |

## dim_store
store_id, store_name, state, segment (VALUE, MAINSTREAM, UPSCALE, CONFLICTING), sales_area_sqft

## dim_product
upc, description, manufacturer, category, sub_category, product_size

## dim_date
week_end_date, year, month
