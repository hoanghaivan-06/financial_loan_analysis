# Báo cáo Danh mục Cho vay & Rủi ro Tín dụng

Dự án làm sạch, chuẩn hóa dữ liệu theo mô hình **Star Schema** bằng SQLite/SQL và xây dựng báo cáo định kỳ / phân tích ad-hoc trên **Power BI** cho bộ dữ liệu cho vay cá nhân Lending Club (`39.717` khoản vay, giai đoạn 06/2007 – 12/2011).

## 1. Xử lý chất lượng dữ liệu

Dữ liệu gốc `loan.csv` có `111` cột, trong đó nhiều cột không dùng được cho báo cáo:
- Loại **54 cột bị `NULL` 100%** và **9 cột chỉ có 1 giá trị duy nhất** (hằng số).
- Chuẩn hóa định dạng bằng SQL ([01_clean_and_star_schema.sql](sql/01_clean_and_star_schema.sql)):
  - Tách số tháng từ chuỗi `" 36 months"` / `" 60 months"`.
  - Chuyển `int_rate` và `revol_util` từ chuỗi có dấu `%` sang số thực.
  - Chuẩn hóa ngày giải ngân `issue_d` (`Dec-11` → `2011-12-01`).
  - Gộp `home_ownership = 'NONE'` vào `'OTHER'` và phân tầng thu nhập (`income_tier`) để tránh bị lệch bởi ngoại lệ thu nhập `$6M`.

## 2. Mô hình dữ liệu (Star Schema)

Dữ liệu sạch được tách thành 4 bảng trong `data/clean/` để nối quan hệ `1-nhiều` trong Power BI:
- `fact_loans`: thông tin định lượng từng khoản vay (`39.717` dòng).
- `dim_date`: bảng thời gian theo tháng/quý/năm.
- `dim_borrower`: hồ sơ khách hàng và tầng thu nhập.
- `dim_grade`: phân hạng tín dụng `A → G` kèm nhóm rủi ro (`Low / Medium / High Risk`).

## 3. Một số kết quả chính từ SQL

- **Quy mô danh mục:** `39.717` khoản vay, tổng giải ngân **`$434.81M`**, tổng tiền đã thu về (gồm cả lãi, chưa trừ chi phí) **`$482.70M`**.
- **Tỷ lệ nợ xấu (`Charged Off`):** **`14.17%`** tính trên toàn bộ danh mục (hoặc **`14.59%`** nếu chỉ tính trên các khoản đã đóng sổ, loại `1.140` khoản `Current`).
- **Rủi ro theo hạng tín dụng (`Grade`):** tăng đều từ **`5.97%`** (`Grade A`) lên **`31.96%`** (`Grade G`).
- **Kỳ hạn vay:** kỳ hạn `60 tháng` có tỷ lệ nợ xấu **`22.60%`**, cao gấp đôi kỳ hạn `36 tháng` (`11.09%`).
- **Mục đích vay:** `debt_consolidation` chiếm tỷ trọng lớn nhất (`46.93%`), còn `small_business` có tỷ lệ nợ xấu cao nhất (`25.98%`).

Chi tiết 6 truy vấn KPI (bao gồm tăng trưởng giải ngân `MoM%` bằng `CTE` + `LAG`) xem tại [02_kpi_and_adhoc_queries.sql](sql/02_kpi_and_adhoc_queries.sql), 7 truy vấn phân tích sâu tại [03_analysis_queries.sql](sql/03_analysis_queries.sql) và kết quả chạy thực tế tại [query_results_summary.txt](outputs/query_results_summary.txt).

**Nhận định và đề xuất đầy đủ xem tại [ANALYSIS.md](ANALYSIS.md)**, ví dụ: nhóm Grade D–G chiếm 30.4% số tiền giải ngân nhưng chiếm 48.3% số tiền nợ xấu; kỳ hạn 60 tháng có nợ xấu cao hơn 36 tháng ở mọi Grade từ A đến F.


## 4. Cách chạy lại pipeline

```bash
python scripts/run_sql_pipeline.py
```

Lệnh này sẽ tạo database SQLite tại `data/loan_reporting.db`, xuất 4 file CSV sạch vào `data/clean/` cho Power BI và lưu kết quả 6 truy vấn vào `outputs/query_results_summary.txt`.
