# Phân tích danh mục cho vay Lending Club (2007–2011)

Tài liệu này tóm tắt những gì rút ra được từ dữ liệu. Mọi con số lấy từ các truy vấn trong thư mục `sql/` (kết quả đầy đủ ở `outputs/query_results_summary.txt`).

**Quy ước:**
- **Nợ xấu** = khoản vay có trạng thái `Charged Off`.
- Các phân tích Q7–Q13 chỉ tính **khoản đã đóng sổ** (`Fully Paid` + `Charged Off` = 38.577 khoản). Loại 1.140 khoản `Current` vì chưa biết kết cục cuối cùng. Vì vậy tỷ lệ nợ xấu ở đây là **14.59%** (không phải 14.17% như khi tính trên toàn bộ danh mục).

---

## 1. Bức tranh chung

- Danh mục có 39.717 khoản vay, giải ngân **\$434.81M**, trong đó nợ xấu chiếm **\$66.14M** (15.2% số tiền giải ngân).
- Khoản nợ xấu chỉ thu về được khoảng **58%** số tiền đã giải ngân (\$38.48M trên \$66.14M), tức mỗi khoản nợ xấu vẫn mất trung bình khoảng 42% vốn. Trong khi khoản tốt thu về **1.20 lần** số tiền giải ngân (đã gồm lãi).
- Quy mô tăng rất nhanh: 251 khoản (2007) lên 21.656 khoản (2011). Riêng 2011 chiếm 54.5% danh mục.

## 2. Những phát hiện chính

### 2.1. Hạng tín dụng (Grade) phân biệt rủi ro rất rõ
Tỷ lệ nợ xấu tăng đều từ **5.97%** (Grade A) lên **31.96%** (Grade G). Lãi suất cũng tăng theo (7.34% lên 21.40%), nhưng mức tăng lãi suất không bù hết rủi ro (xem 2.2).

### 2.2. Nhóm D–G là điểm nóng của danh mục
- Nhóm D–G chiếm **30.4%** số tiền giải ngân nhưng chiếm **48.3%** tổng số tiền nợ xấu.
- Ngược lại, Grade A chiếm 19.5% số tiền giải ngân nhưng chỉ 6.9% số tiền nợ xấu.

### 2.3. Kỳ hạn 60 tháng rủi ro cao hơn rõ rệt, kể cả khi cùng Grade
Tổng thể: 60 tháng là **22.60%** so với **11.09%** của 36 tháng. Vì khoản vay 60 tháng thường rơi vào Grade thấp, mình kiểm tra thêm bằng cách so **trong cùng một Grade** (Q13):

| Grade | Nợ xấu 36 tháng | Nợ xấu 60 tháng |
|---|---:|---:|
| A | 5.9% | 9.4% |
| B | 10.6% | 18.8% |
| C | 14.7% | 24.1% |
| D | 18.0% | 29.0% |
| E | 20.3% | 30.0% |
| F | 26.5% | 34.4% |
| G | 37.5% | 32.9% |

Kỳ hạn 60 tháng đều cao hơn ở các Grade A–F, nên đây không chỉ là hiệu ứng của Grade. Riêng Grade G chỉ có 299 khoản đã đóng sổ nên chênh lệch ngược chiều này không đủ cơ sở để kết luận.

### 2.4. Khoản vay lớn, thu nhập thấp và DTI cao đều đi cùng rủi ro cao hơn
- **Quy mô khoản vay:** khoản trên \$20K có nợ xấu **20.25%**, so với 12.83% ở nhóm \$5K–10K.
- **Thu nhập:** nhóm dưới \$40K có nợ xấu **17.72%**, nhóm trên \$100K chỉ **10.39%**.
- **DTI (nợ trên thu nhập):** nợ xấu tăng từ **12.61%** (DTI ≤ 10) lên **17.00%** (DTI 20–25). Nhóm DTI > 25 giảm xuống 13.96% nhưng chỉ có 623 khoản, quá ít để diễn giải.

### 2.5. Lãi suất chưa theo kịp rủi ro của lứa 2011
Tỷ lệ nợ xấu theo năm giải ngân: 2009 là 12.60%, 2010 là 12.88%, nhưng **2011 lên 15.87%**, trong khi lãi suất bình quân gần như không đổi (12.19% / 11.75% / 12.06%). Cần kiểm tra thêm cơ cấu Grade và kỳ hạn của lứa 2011 để biết nguyên nhân.

### 2.6. Thiếu thông tin thời gian làm việc là một tín hiệu cảnh báo
1.033 khoản không có `emp_length` có nợ xấu **22.07%**, cao hơn nhóm có thông tin (14.38%). Với báo cáo, đây vừa là vấn đề chất lượng dữ liệu vừa là nhóm nên theo dõi riêng.

### 2.7. Một kết quả ngược trực giác: khoản "Verified" lại có nợ xấu cao hơn
| Trạng thái xác minh | Nợ xấu | Khoản vay TB | Lãi suất TB |
|---|---:|---:|---:|
| Not Verified | 12.83% | \$8.387 | 11.17% |
| Source Verified | 14.82% | \$9.971 | 12.01% |
| Verified | 16.80% | \$15.539 | 12.91% |

Không nên kết luận "xác minh làm tăng rủi ro". Nhiều khả năng khoản vay lớn và rủi ro cao mới bị yêu cầu xác minh, nên nhóm Verified vốn đã khác nhóm còn lại.

## 3. Gợi ý cho báo cáo theo dõi định kỳ

1. Theo dõi hàng tháng: tổng giải ngân, tỷ lệ nợ xấu, **tỷ trọng giải ngân nhóm Grade D–G** và **tỷ trọng kỳ hạn 60 tháng**.
2. Tách riêng các nhóm rủi ro cao để báo cáo: kỳ hạn 60 tháng từ Grade C trở xuống, khoản vay trên \$20K, DTI trên 20, hồ sơ thiếu `emp_length`.
3. Báo cáo tỷ lệ nợ xấu theo **năm giải ngân (vintage)**, vì khoản vay mới chưa đủ thời gian để lộ nợ xấu và dễ bị đánh giá thấp rủi ro.

## 4. Giới hạn cần nêu rõ

- **Chỉ là mô tả, không chứng minh nguyên nhân.** Các kết quả trên cho biết nhóm nào đi cùng rủi ro cao, chưa chứng minh yếu tố đó gây ra rủi ro.
- **Dữ liệu cũ và của Mỹ** (Lending Club, 2007–2011), không đại diện cho khách hàng ngân hàng Việt Nam.
- **Nợ xấu chỉ tính `Charged Off`.** Chưa xét các khoản trả chậm nhưng chưa bị xóa nợ. Phân tích cũng chưa xét thời điểm vỡ nợ.
- **Chưa tính được lợi nhuận.** Thiếu chi phí vốn và chi phí vận hành, nên "thu về 1.20 lần" là số tiền thu thô, không phải lãi. Con số `total_received = $482.70M` ở KPI cũng là tổng tiền thu thô và gồm cả các khoản `Current` chưa kết thúc.
- Các nhóm nhỏ (Grade G, DTI > 25, `OTHER` về nhà ở) có ít khoản vay nên chênh lệch có thể chỉ là ngẫu nhiên.
