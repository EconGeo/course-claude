"""Reference: extract real per-REIT and sector data from NAREIT REITWatch PDF.

Download the latest REITWatch from:
    https://www.reit.com/sites/default/files/reitwatch/RWYYMM.pdf
(e.g., RW2604.pdf = April 2026)

Run:
    /Users/andrew.mueller/y/bin/python parse_reitwatch.py /tmp/RWYYMM.pdf
    /Users/andrew.mueller/y/bin/python parse_reitwatch.py /tmp/RWYYMM.pdf PLD REXR

REITWatch sector pages (typical layout — page numbers shift slightly year-over-year):
    Office (~36), Retail (~37), Residential (~38),
    Diversified / Health Care / Lodging (~39),
    Self Storage / Telecom / Data Centers / Gaming / Specialty (~40)

Per-REIT column layout on sector pages (left-to-right):
    Name | Ticker | Price | 52Wk Hi | 52Wk Lo | FFO 2026E | FFO 2027E |
    P/FFO 2026E | P/FFO 2027E | FFO Growth | FFO Payout | Debt/EBITDA |
    TR Mar | TR QTD | TR YTD | TR 1Yr | TR 3Yr | TR 5Yr | Dividend Yield |
    Equity MCap | Implied MCap | Debt Ratio | Avg Vol | Avg $Vol | Rel Liq | Rating
"""
import sys
import pypdf


def parse_reitwatch(path, tickers=None):
    reader = pypdf.PdfReader(path)
    print(f"Pages: {len(reader.pages)}")

    target_tickers = set(t.upper() for t in (tickers or []))
    found_any = False

    for i in range(35, len(reader.pages)):
        text = reader.pages[i].extract_text()
        lines = text.split("\n")
        for line in lines:
            parts = line.strip().split()
            if not parts:
                continue
            # Look for AVERAGE rows (sector summary)
            if parts[0] == "AVERAGE" and len(parts) >= 11:
                try:
                    print(f"PAGE {i+1} AVG: P/FFO 2026E={parts[6]:>6} "
                          f"P/FFO 2027E={parts[7]:>6} "
                          f"Payout={parts[9]:>6}")
                except (ValueError, IndexError):
                    pass
                continue
            # Look for specific tickers if requested
            if target_tickers:
                # Tickers are 3-5 uppercase letters; appear as a standalone token
                for token in parts:
                    if token in target_tickers:
                        try:
                            tidx = parts.index(token)
                            # Columns following ticker: price, 52WH, 52WL, FFO26, FFO27, P/FFO26, P/FFO27
                            print(f"PAGE {i+1} {token:6s}: price={parts[tidx+1]:>8} "
                                  f"FFO26={parts[tidx+4]:>6} P/FFO26={parts[tidx+6]:>6} "
                                  f"P/FFO27={parts[tidx+7]:>6}")
                            found_any = True
                        except (IndexError, ValueError):
                            pass

    if target_tickers and not found_any:
        print(f"No matches found for: {sorted(target_tickers)}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: parse_reitwatch.py <path/to/RWYYMM.pdf> [TICKER1 TICKER2 ...]")
        sys.exit(1)
    parse_reitwatch(sys.argv[1], sys.argv[2:] if len(sys.argv) > 2 else None)
