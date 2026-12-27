import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RAW_CSV = ROOT / "loan.csv"
DB_PATH = ROOT / "data" / "loan_reporting.db"
CLEAN_DIR = ROOT / "data" / "clean"
SQL_DIR = ROOT / "sql"
OUT_DIR = ROOT / "outputs"

# file gốc có 111 cột nhưng phần lớn là NULL hoặc chỉ có 1 giá trị, chỉ lấy 22 cột cần dùng
KEEP_COLS = [
    "id", "member_id", "issue_d", "loan_amnt", "funded_amnt", "term", "int_rate",
    "installment", "grade", "sub_grade", "emp_length", "home_ownership", "annual_inc",
    "verification_status", "loan_status", "purpose", "addr_state", "dti", "revol_util",
    "total_pymnt", "recoveries", "pub_rec_bankruptcies",
]


def main():
    CLEAN_DIR.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    print("đọc loan.csv")
    df = pd.read_csv(RAW_CSV, usecols=KEEP_COLS, low_memory=False)
    # issue_d đang là "Dec-11", đổi sang 2011-12-01 để sort và tính theo tháng
    df["issue_date"] = pd.to_datetime(df["issue_d"], format="%b-%y").dt.strftime("%Y-%m-%d")

    conn = sqlite3.connect(DB_PATH)
    df.to_sql("raw_loans", conn, if_exists="replace", index=False)

    print("chạy sql làm sạch")
    conn.executescript((SQL_DIR / "01_clean_and_star_schema.sql").read_text(encoding="utf-8"))

    for table in ["fact_loans", "dim_date", "dim_borrower", "dim_grade"]:
        data = pd.read_sql_query(f"select * from {table}", conn)
        data.to_csv(CLEAN_DIR / f"{table}.csv", index=False)
        print(f"  {table}: {len(data)} dòng")

    # ghép 2 file query lại, tách theo dấu ; rồi chạy từng query
    text = (SQL_DIR / "02_kpi_and_adhoc_queries.sql").read_text(encoding="utf-8")
    text += "\n" + (SQL_DIR / "03_analysis_queries.sql").read_text(encoding="utf-8")

    results = []
    for block in text.split(";"):
        block = block.strip()
        if not block:
            continue
        lines = block.splitlines()
        title = next((l for l in lines if l.startswith("-- q")), None)
        query = "\n".join(l for l in lines if not l.startswith("--"))
        if title is None or not query.strip():
            continue
        out = pd.read_sql_query(query, conn)
        print("\n" + title)
        print(out.to_string(index=False))
        results.append(title + "\n" + out.to_string(index=False) + "\n")

    (OUT_DIR / "query_results_summary.txt").write_text("\n".join(results), encoding="utf-8")
    conn.close()


if __name__ == "__main__":
    main()
