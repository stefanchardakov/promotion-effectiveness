"""Build the model in DuckDB, run the checks, export results and draw charts."""
from pathlib import Path
import duckdb
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
TYPES = ["Price cut only", "Display only", "Feature only", "Feature + display"]


def build(con) -> None:
    for name in ["01_model", "02_fact", "03_baseline", "04_analysis"]:
        con.execute((ROOT / "sql" / f"{name}.sql").read_text())


def bootstrap_ci(con, n_boot: int = 2000, seed: int = 42) -> pd.DataFrame:
    """95% interval for unit uplift, resampling whole stores.

    Weeks within one store are related, so stores (not rows) are resampled.
    """
    totals = con.execute("""
        SELECT category, promo_type, store_id,
               SUM(units) AS units, SUM(baseline_units) AS baseline
        FROM comparable GROUP BY ALL ORDER BY ALL
    """).df()
    rng = np.random.default_rng(seed)
    rows = []
    for (category, promo_type), g in totals.groupby(["category", "promo_type"]):
        units, base = g["units"].to_numpy(), g["baseline"].to_numpy()
        pick = rng.integers(0, len(g), size=(n_boot, len(g)))
        sims = units[pick].sum(axis=1) / base[pick].sum(axis=1) - 1
        low, high = np.percentile(sims, [2.5, 97.5])
        rows.append((category, promo_type, low, high))
    return pd.DataFrame(rows, columns=["category", "promo_type", "uplift_low", "uplift_high"])


def charts(by_type: pd.DataFrame) -> None:
    for column, title, filename in [
        ("unit_uplift", "Unit sales against baseline", "unit_uplift.png"),
        ("revenue_change", "Revenue against baseline", "revenue_change.png"),
    ]:
        table = by_type.pivot(index="category", columns="promo_type", values=column)[TYPES] * 100
        ax = table.plot.bar(figsize=(10, 5), rot=0, width=0.8)
        ax.set_title(title)
        ax.set_ylabel("% change")
        ax.set_xlabel("")
        ax.axhline(0, color="black", linewidth=0.8)
        ax.legend(title="")
        plt.tight_layout()
        plt.savefig(ROOT / "images" / filename, dpi=150)
        plt.close()


def main() -> None:
    con = duckdb.connect()
    for name in ["sales", "stores", "products"]:
        path = ROOT / "data" / "processed" / f"{name}.csv"
        con.execute(f"CREATE TABLE raw_{name} AS SELECT * FROM read_csv_auto(?, sample_size=-1)", [str(path)])
    build(con)
    out = ROOT / "outputs"
    checks = con.execute((ROOT / "sql" / "05_checks.sql").read_text()).df()
    checks.to_csv(out / "quality_checks.csv", index=False)

    by_type = con.execute("SELECT * FROM uplift_by_type ORDER BY category, promo_type").df()
    by_type = by_type.merge(bootstrap_ci(con), on=["category", "promo_type"])
    by_type.round(4).to_csv(out / "uplift_by_type.csv", index=False)
    for table, order in [("price_cut_by_product", "revenue_change DESC"),
                         ("uplift_by_depth", "category, discount_band"),
                         ("store_index", "segment, rank_in_segment")]:
        con.execute(f"SELECT * FROM {table} ORDER BY {order}").df().round(4).to_csv(out / f"{table}.csv", index=False)
    charts(by_type)

    # Star schema export for Power BI (not committed: it contains the source data).
    pbi = ROOT / "data" / "processed" / "powerbi"
    pbi.mkdir(exist_ok=True)
    for table in ["fact_sales", "dim_store", "dim_product", "dim_date"]:
        con.execute(f"COPY {table} TO '{pbi / (table + '.csv')}' (HEADER)")

    print(checks.to_string(index=False))
    print(by_type.round(3).to_string(index=False))


if __name__ == "__main__":
    main()
