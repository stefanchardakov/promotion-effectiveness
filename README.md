# Did the promotion work? Grocery promotion effectiveness

**Question:** how much do price cuts, displays and features add to sales, and which price cuts cost revenue?

**Answer:** promotions with visibility (feature and/or display) raised both units and revenue in all four categories.
A shelf price cut on its own was much weaker, and on pretzels it lost revenue.

![Revenue against baseline](images/revenue_change.png)

## Findings

Change against baseline. Dollars are in the source data (US grocery, 2009 to 2011).

| Category | Price cut only: units | Price cut only: revenue | Feature + display: units | Feature + display: revenue |
| --- | --- | --- | --- | --- |
| Pretzels (bag snacks) | +14% | -6% | +146% | +97% |
| Cold cereal | +31% | +4% | +353% | +226% |
| Frozen pizza | +74% | +38% | +290% | +193% |
| Oral hygiene | +52% | +13% | +236% | +125% |

- 12 of 54 products with enough data lost revenue on a price cut alone: 6 of 15 pretzel lines, 3 of 15 cereals, 3 of 12 oral hygiene lines and no pizzas.
- On pretzels, cuts of 30% or more went with only an 8% unit uplift and 32% less revenue.
- On frozen pizza, deeper cuts went with much higher uplift: 30% or more gave +173% units and +83% revenue.

Intervals and all figures: [`outputs/`](outputs).

## Recommendations
1. Stop shelf-only price cuts on the pretzel lines that lose revenue, or test them with a display. Check margin first.
2. Give feature and display space to frozen pizza and cereal, where the extra revenue was largest. Test whether this holds when space is limited.
3. Before repeating any deep discount, get cost data. Revenue up does not mean profit up.

## Method
1. SQL (DuckDB) builds a star schema and labels each store-product-week with a promotion type.
2. **Baseline** = average units in non-promoted weeks over the previous 13 weeks, same store and product, at least 4 such weeks.
3. **Uplift** = total units / total baseline units - 1.
4. 95% intervals come from resampling stores 2,000 times.

**Check on the baseline:** applied to non-promoted weeks, it is within 1.3% of actual sales in every category, so it is not what creates the large uplifts.

## Limits
- This is association, not proof. Retailers choose when to promote, often around expected demand.
- No cost data, so nothing here is about profit.
- Stockpiling (sales borrowed from later weeks) and switching from other products are not measured.
- "Display only" and "Feature only" weeks often carry a price reduction too, so their uplift is not from visibility alone.
- Stock-outs cannot be seen. The data is old and from the United States.

## Run it
The data is not included. Download "Breakfast at the Frat" from [dunnhumby Source Files](https://www.dunnhumby.com/source-files/) and unzip it.

```
pip install -r requirements.txt
python src/prepare.py "path/to/dunnhumby - Breakfast at the Frat.xlsx"
python src/run.py
python -m pytest
```

## Layout
`sql/` model, baseline, analysis and checks · `src/` run scripts · `tests/` baseline tests · `outputs/` results · `powerbi/` measures and build steps · `docs/` data dictionary · [`decisions.md`](decisions.md) choices made

## Data and licence
Source: dunnhumby, Breakfast at the Frat, © dunnhumby. All rights in the data remain with dunnhumby; only summary results are included here.
The MIT licence covers the code only.
