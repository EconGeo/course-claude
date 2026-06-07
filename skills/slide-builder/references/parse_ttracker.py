"""Reference: extract real sector data from NAREIT T-Tracker.

Download the latest T-Tracker XLSX from:
    https://www.reit.com/sites/default/files/YYYY-MM/T_TrackerYYYYQN.xlsx

Run:
    /Users/andrew.mueller/y/bin/python parse_ttracker.py /tmp/T_TrackerYYYYQN.xlsx

Prints:
  - Same-store NOI growth YoY by sector (annual averages of quarterly data)
  - Implied cap rate by sector (most recent quarter)

The script is intended as a template. Adapt the SECTORS and YEARS lists for
your own slice, and pipe the output into _data_fetch.py constants.
"""
import sys
import warnings
import openpyxl

warnings.filterwarnings("ignore")


def parse_ttracker(path):
    wb = openpyxl.load_workbook(path, data_only=True)
    ws = wb["Chart Data"]

    # Header row 2: ('millions of dollars', 2000.1, 2000.2, ...)
    header = list(ws.iter_rows(min_row=2, max_row=2, values_only=True))[0]
    qcol = {q: i for i, q in enumerate(header)}

    # Same-Store NOI section starts ~row 99
    print("=== Same-Store NOI growth YoY by sector (annual avg) ===")
    sectors_ss = ["Office", "Industrial", "Retail", "Residential",
                  "Self Storage", "Health Care"]
    years_quarters = {
        y: [y + 0.1, y + 0.2, y + 0.3, y + 0.4]
        for y in range(2019, 2026)
    }
    for sector in sectors_ss:
        for r, row in enumerate(ws.iter_rows(min_row=99, max_row=120,
                                              values_only=True), start=99):
            if row[0] and str(row[0]).strip() == sector:
                annual = {}
                for year, qs in years_quarters.items():
                    vals = [row[qcol[q]] for q in qs
                            if q in qcol and row[qcol[q]] not in (0, None)]
                    if vals:
                        annual[year] = round(sum(vals) / len(vals), 1)
                print(f"  {sector:18s}: {annual}")
                break

    # Implied Cap Rate section starts ~row 297
    print("\n=== Implied Cap Rate by sector (latest quarter) ===")
    latest_q = max(q for q in header[1:] if isinstance(q, (int, float)))
    print(f"  Latest quarter: {latest_q}")
    for r, row in enumerate(ws.iter_rows(min_row=297, max_row=320,
                                          values_only=True), start=297):
        if row[0] is None or not str(row[0]).strip():
            continue
        first = str(row[0]).strip()
        if first in ("Implied Cap Rate", "Percent"):
            continue
        val = row[qcol[latest_q]]
        if val is None or val == 0:
            continue
        print(f"  {first:25s}: {val:.2f}%")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: parse_ttracker.py <path/to/T_TrackerYYYYQN.xlsx>")
        sys.exit(1)
    parse_ttracker(sys.argv[1])
