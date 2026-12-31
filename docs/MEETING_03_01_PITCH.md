# KỊCH BẢN TRÌNH BÀY 10 PHÚT — TEAM DATA (CHỦ NHẬT 03/01/2027)

- **Người trình bày:** Gia Khánh (Lead Team Data)
- **Thời lượng chuẩn:** 10 phút trình bày + thảo luận chung với PM, Team Engineer (Trình) & Team UX (Khánh Ly)
- **Mục tiêu cốt lõi:** Giúp cả 3 team nhìn thấy hình hài thật của dữ liệu học bổng thực tế và **chốt ngay cấu trúc dữ liệu (Schema) + phạm vi thu thập cho Sprint 2**.

---

## Phần 1 (Phút 0:00 – 2:30): Kết quả Research Thực tế 6 Trường Đại học
**Thông điệp chính:** Team Data đã khảo sát 6 trường đại diện cho các mô hình khác nhau (Công lập miền Trung: *Bách khoa ĐN, Kinh tế Huế*; Công lập tự chủ Top HN/HCM: *NEU, UEH*; Tư thục/Quốc tế xét sớm từ lớp 12: *FPT, VinUni*) kèm đối chứng Quỹ ngoài trường (*Tiếp sức đến trường*) & Du học.

**5 điểm khác biệt thực tế ảnh hưởng trực tiếp tới thiết kế Database & UI:**
1. **Nguồn phân mảnh:** Tư thục có trang web riêng; công lập nhúng trong PDF Đề án tuyển sinh & bài đăng CTSV -> Giai đoạn đầu cần thu thập bán tự động có kiểm chứng, chưa nên viết bot crawl tự động hàng loạt.
2. **1 chương trình có nhiều bậc thưởng & khác thời hạn:** Cùng gọi là "Học bổng 100%" nhưng có trường miễn **1 học kỳ đầu** (*Kinh tế Huế*), có trường miễn **cả 4 năm** (*FPT, VinUni*) kèm **điều kiện GPA duy trì hàng năm**; có trường cấp **tiền theo tháng** (*Bách khoa ĐN*).
3. **Khác nhau hoàn toàn về cách nộp:** Có loại **xét tự động khi nhập học**, nhưng có loại học sinh **lớp 12 phải nộp hồ sơ/bài luận/thi riêng từ sớm** (nếu đợi đỗ ĐH mới tìm là đã hết hạn).
4. **Quy tắc điểm & giới hạn ngành:** Nhiều trường xét điểm thi THPT **không cộng điểm ưu tiên**, hoặc chỉ cấp cho một số ngành chiến lược (CNTT, Bán dẫn, Kỹ sư tài năng).
5. **Không phải học bổng nào cũng gắn cố định với 1 trường ĐH:** Học bổng quỹ xã hội (*Tiếp sức đến trường*, *Vallet*) áp dụng cho tân SV mọi trường -> Database không nên ép khóa ngoại `1 học bổng - 1 trường NOT NULL`.

---

## Phần 2 (Phút 2:30 – 6:00): Đề xuất Cấu trúc Dữ liệu (Schema v1.0) & Demo 12 Bản ghi Mẫu
**Mở trực tiếp file:** `docs/DATA_DICTIONARY.md` và `data/samples/scholarships_sample_v1.json` (hoặc bản `.csv` trên Google Sheets).

- **Cấu trúc 6 nhóm trường gọn & thực dụng:**
  1. *Định danh & Nguồn cấp:* `scope`, `provider_name`, `university_codes` (hỗ trợ 1 trường, nhiều trường, `["ALL"]` hoặc du học).
  2. *Đối tượng & Phân loại:* `target_stage` (`lop_12`, `tan_sinh_vien`, `sinh_vien_dai_hoc`), `scholarship_type`, `applicable_majors`, `target_tags`.
  3. *Giá trị & Bậc thưởng:* `value_display_text`, `duration` (1 kỳ / 1 năm / 4 năm), `value_min_vnd`–`value_max_vnd` (để sort/filter), và mảng `value_tiers` (lưu các mức 100%, 70%, 50%).
  4. *Điều kiện xét, Duy trì & Hồ sơ:* `eligibility_summary` (hiển thị dễ đọc), `eligibility_criteria` (JSON có cấu trúc cho bộ lọc & tính năng Suggest sau này), `renewal_condition` (điều kiện duy trì), `application_method`, `deadline_date`, `status`.
  5. *Mô tả ngắn & Từ khóa tìm kiếm.*
  6. *Truy vết nguồn:* `source_url`, `source_type`, `verified_by`, `verified_at`.
- **Demo nhanh 3 bản ghi mẫu đối lập nhau trong tập 12 bản ghi mẫu:**
  - *Mẫu 1 (Kinh tế Huế):* Xét tự động theo điểm THPT không tính điểm ưu tiên, chia 2 mức 100% và 50% HK1.
  - *Mẫu 2 (ĐH FPT / VinUni):* Nộp hồ sơ sớm từ lớp 12, học bổng toàn khóa 4 năm có điều kiện duy trì GPA.
  - *Mẫu 3 (Tiếp sức đến trường):* Học bổng quỹ vượt khó áp dụng mọi trường ĐH, có đợt xét riêng cho tân SV Quảng Trị.

---

## Phần 3 (Phút 6:00 – 8:00): Checklist Kiểm chứng Thông tin (Đảm bảo Độ tin cậy)
**Mở nhanh file:** `docs/VERIFICATION_CHECKLIST.md` + kết quả chạy `validate_samples.py`.

- **Phân hạng nguồn rõ ràng:** Chỉ lấy nguồn Cấp 1–3 (PDF Đề án tuyển sinh, web `.edu.vn`, cổng Bộ GD&ĐT/Quỹ chính thức, Fanpage tích xanh); **cấm** copy từ blog tổng hợp không rõ nguồn/năm.
- **Quy trình kiểm chứng 5 bước (Nguyên tắc 4 mắt + Script kiểm tra tự động).**
- **Giải pháp cho thực tế đầu năm chưa có Đề án tuyển sinh 2027:** Với các học bổng duy trì thường niên hàng năm, lấy thông tin chính thống của năm gần nhất và gắn trạng thái `annual_reference` (*"Học bổng thường niên – Tham khảo năm gần nhất"*) để dữ liệu luôn đầy đủ mà vẫn trung thực 100% với người dùng.

---

## Phần 4 (Phút 8:00 – 10:00): 4 Điểm Cần Chốt Chung Để Bước Sang Sprint 2

1. **Chốt với Team Engineer (Trình):**
   - Hiện trạng trên `hocgi.vn` đã có bảng `universities` và `majors` với định dạng mã (`id`/`code`) như thế nào để Team Data xin bản export map chuẩn 100%?
   - Sơ đồ DB của Engineer dự kiến lưu `value_tiers` và `eligibility_criteria` dạng JSON hay tách bảng phụ? Cần chỉnh sửa/thêm bớt trường nào trong Schema đề xuất của Team Data không?
2. **Chốt với Team UX (Khánh Ly):**
   - Từ research 3 website học bổng, các bộ lọc (Filter) nào trên UI sẽ được ưu tiên (Đối tượng, Trường, Loại học bổng, Mức hỗ trợ, Hạn nộp...)?
   - Độ dài tối đa của `title`, `short_description`, `value_display_text` trên thẻ Card là bao nhiêu để Team Data quy chuẩn cách viết ngay từ Sprint 2?
3. **Chốt với PM & Cả 3 Team về Phạm vi Sprint 2:**
   - Thống nhất danh sách ưu tiên thu thập đợt 1 ở Sprint 2 (ví dụ: 20–25 trường ĐH trọng điểm miền Trung/HN/HCM + nhóm Quỹ học bổng cho HS lớp 12 & Tân SV Quảng Trị).
