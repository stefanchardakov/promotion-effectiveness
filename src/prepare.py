"""Convert the dunnhumby workbook into CSV files that SQL can read quickly."""
import sys
from pathlib import Path
import pandas as pd

SHEETS = {"dh Transaction Data": "sales", "dh Store Lookup": "stores", "dh Products Lookup": "products"}


def main(workbook: str, out_dir: str = "data/processed") -> None:
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    for sheet, name in SHEETS.items():
        # Each sheet has a title row above the real header, and empty trailing columns.
        df = pd.read_excel(workbook, sheet_name=sheet, header=1,
                           usecols=lambda c: not str(c).startswith("Unnamed"))
        df = df.dropna(how="all")
        df.columns = [c.lower() for c in df.columns]
        df.to_csv(out / f"{name}.csv", index=False)
        print(f"{name}: {len(df):,} rows")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit('Usage: python src/prepare.py "path/to/dunnhumby - Breakfast at the Frat.xlsx"')
    main(sys.argv[1])
