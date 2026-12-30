"""Check the baseline logic on a tiny made-up series where the answer is known."""
from pathlib import Path
import duckdb
import pytest

SQL = Path(__file__).resolve().parents[1] / "sql"


@pytest.fixture
def fact():
    con = duckdb.connect()
    con.execute("""
        CREATE TABLE raw_sales AS
        SELECT DATE '2020-01-01' + CAST(7 * i AS INTEGER) AS week_end_date,
               1 AS store_num, 100 AS upc,
               CASE WHEN i = 5 THEN 30 WHEN i = 6 THEN 12 ELSE 10 END AS units,
               5 AS visits,
               CASE WHEN i = 5 THEN 45.0 WHEN i = 6 THEN 24.0 ELSE 20.0 END AS spend,
               CASE WHEN i = 5 THEN 1.5 ELSE 2.0 END AS price,
               2.0 AS base_price, 0 AS feature, 0 AS display,
               CASE WHEN i = 5 THEN 1 ELSE 0 END AS tpr_only
        FROM range(7) t(i)
    """)
    for name in ["02_fact", "03_baseline"]:
        con.execute((SQL / f"{name}.sql").read_text())
    return con.execute("SELECT * FROM fact_sales ORDER BY week_end_date").df()


def test_needs_four_prior_weeks(fact):
    assert fact["baseline_units"].iloc[:4].isna().all()
    assert fact["baseline_units"].iloc[4] == 10


def test_promoted_week_compared_with_normal_weeks(fact):
    row = fact.iloc[5]
    assert row["promo_type"] == "Price cut only"
    assert row["baseline_units"] == 10
    assert row["discount_depth"] == pytest.approx(0.25)


def test_promotion_is_left_out_of_later_baselines(fact):
    assert fact["baseline_units"].iloc[6] == 10
