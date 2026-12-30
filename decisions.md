# Decisions

| Choice | Why | Rejected |
| --- | --- | --- |
| Baseline from the previous 13 non-promoted weeks | Follows recent demand; easy to explain | Whole-period average (ignores trend and season); a forecasting model (harder to defend) |
| At least 4 prior weeks | Fewer gives an unstable average | No minimum |
| Ratio of totals | Small stores with tiny sales would dominate an average of percentages | Mean of weekly uplift |
| Resample stores, not rows | Weeks in one store are related | Row-level resampling (intervals too narrow) |
| Zero-price rows excluded | A recording error, not a free product | Treating them as 100% discounts |
| Unusual units-per-visit rows kept | Real shoppers do bulk buy; only 67 rows | Deleting outliers |
| Conflicting store segments labelled CONFLICTING | The source gives two answers for 2 stores | Picking one |
| DuckDB | Real SQL with no server to install | SQL Server (more setup for anyone re-running) |
