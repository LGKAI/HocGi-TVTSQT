# CHECKLIST KIỂM CHỨNG THÔNG TIN HỌC BỔNG (DATA VERIFICATION CHECKLIST)

- **Phiên bản:** v1.0 (Đầu ra Sprint 1 — Team Data)
- **Mục đích:** Đảm bảo 100% dữ liệu học bổng đưa vào `hocgi.vn` (bắt đầu từ bộ ≥ 10 bản ghi mẫu ở Sprint 1 và mở rộng ở các Sprint tiếp theo) **chính xác, minh bạch, có nguồn gốc chính thống và không gây hiểu nhầm cho học sinh/sinh viên**.

---

## 1. Quy tắc Phân hạng Nguồn Thông tin (Source Trust Hierarchy)

Chỉ chấp nhận thu thập dữ liệu từ **Cấp độ 1, 2, 3**. Tuyệt đối loại bỏ **Cấp độ 4**.

| Cấp độ | Loại nguồn | Ví dụ thực tế | Quy định sử dụng |
| :-: | :--- | :--- | :--- |
| **Cấp 1 (Cao nhất)** | **Đề án tuyển sinh chính thức / Văn bản quy định học bổng của Trường / Cổng Chính phủ & Đại sứ quán** | PDF Đề án tuyển sinh trên `.edu.vn`; Thông báo trên `icd.edu.vn` (Cục HTQT - Bộ GD&ĐT); Website Đại sứ quán | **Ưu tiên số 1.** Dùng làm căn cứ chuẩn nhất khi có mâu thuẫn số liệu. |
| **Cấp 2** | **Chuyên trang Tuyển sinh / Phòng Công tác Sinh viên (CTSV) / Trang chủ Quỹ học bổng** | `tuyensinh.dut.udn.vn`, `hce.edu.vn`, `vinuni.edu.vn`, `fpt.edu.vn`, `tiepsucdentruong.tuoitre.vn` | Được phép dùng trực tiếp; cần kiểm tra ngày đăng bài viết. |
| **Cấp 3** | **Fanpage chính thức có dấu tích xanh / xác thực của Trường, Đoàn Thanh niên Trường hoặc Báo chính thống** | Fanpage Tuyển sinh chính thức của trường, Báo Tuổi Trẻ (với học bổng do báo đồng tổ chức) | Chỉ dùng khi website trường chưa đăng hoặc chỉ đăng dạng ảnh thông báo trên Fanpage chính thức; phải lưu kèm ghi chú ngày đăng. |
| **Cấp 4 (CẤM)** | **Blog cá nhân, web tổng hợp trôi nổi, bài viết trung tâm tư vấn không dẫn nguồn gốc** | Các bài "Top học bổng..." không có link tới thông báo gốc, không ghi năm áp dụng | **Cấm copy trực tiếp.** Chỉ được dùng làm gợi ý từ khóa rồi phải tìm ngược về nguồn Cấp 1–2. |

---

## 2. Checklist 5 Bước Kiểm chứng Bắt buộc Cho Mỗi Bản ghi

Nguyên tắc **4 mắt (Peer Review)**: Người nhập bản ghi tự kiểm bước 1 -> Người duyệt chéo kiểm tra độc lập cả 5 bước trước khi chuyển `review_status` từ `"draft"` sang `"verified"`.

### Bước 1: Kiểm chứng Nguồn gốc & Năm áp dụng
- [ ] Đường dẫn `source_url` mở được bình thường (không bị lỗi 404, không trỏ nhầm về trang chủ chung chung nếu có link bài viết chi tiết).
- [ ] Nguồn thuộc Cấp 1, 2 hoặc 3 (đúng tên miền chính thức của trường/tổ chức).
- [ ] Xác định rõ `academic_year` (năm học áp dụng trên văn bản gốc, ví dụ `2025-2026` hoặc `2026-2027`).
- [ ] **Xử lý trường hợp chưa có thông báo năm mới:** Nếu học bổng là chính sách thường niên hàng năm nhưng trường chưa ra đề án năm mới, đã gắn `is_recurring = true` và `status = "annual_reference"` (không được gắn nhầm thành `"open"` nếu hạn nộp năm cũ đã qua).

### Bước 2: Kiểm chứng Đơn vị cấp & Đối tượng thụ hưởng
- [ ] Phân biệt đúng `provider_name` (Trường tự cấp từ quỹ trường hay Doanh nghiệp/Quỹ ngoài tài trợ thông qua trường).
- [ ] Gắn đúng `target_stage`:
  - Gắn `lop_12` nếu học sinh lớp 12 cần nộp hồ sơ/thi học bổng trước hoặc trong kỳ xét tuyển ĐH.
  - Gắn `tan_sinh_vien` nếu xét cho sinh viên khóa mới trúng tuyển nhập học.
  - Gắn `sinh_vien_dai_hoc` nếu xét cho sinh viên đang theo học (năm 1–4) dựa trên kết quả học tập tại trường.
- [ ] Kiểm tra phạm vi ngành áp dụng (`applicable_majors`): Học bổng áp dụng cho **toàn bộ ngành (`["ALL"]`)** hay **chỉ một số ngành đặc thù** (ví dụ: Kỹ sư tài năng, Vi mạch bán dẫn, CNTT, Khoa học cơ bản)?

### Bước 3: Kiểm chứng Giá trị Học bổng & Điều kiện Duy trì (Hay sai sót nhất)
- [ ] Kiểm tra rõ giá trị là **% học phí** hay **tiền mặt cố định** hay **trợ cấp theo tháng**.
- [ ] Kiểm tra rõ **thời hạn hưởng (`duration`)**: Chỉ miễn **1 học kỳ đầu**, **1 năm học**, hay **toàn khóa 4 năm**? (Tuyệt đối không ghi "100% học phí" chung chung nếu nguồn gốc chỉ ghi "100% học phí học kỳ I").
- [ ] Nếu học bổng có nhiều mức (VD: 100%, 70%, 50%), các mức trong `value_tiers` đã khớp đúng số liệu của từng bậc trên thông báo gốc chưa?
- [ ] `value_min_vnd` và `value_max_vnd` quy đổi ước tính có hợp lý và đảm bảo `value_min_vnd <= value_max_vnd` không?
- [ ] **Kiểm tra Điều kiện duy trì (`renewal_condition`):** Với học bổng kéo dài nhiều kỳ/toàn khóa, văn bản gốc có yêu cầu GPA hoặc điểm rèn luyện tối thiểu mỗi năm để giữ học bổng không? Nếu có, bắt buộc phải ghi rõ vào `renewal_condition`.

### Bước 4: Kiểm chứng Điều kiện Xét duyệt & Phương thức Nộp hồ sơ
- [ ] Nếu xét theo điểm thi THPT: Văn bản gốc quy định **có cộng điểm ưu tiên hay không cộng điểm ưu tiên**? Tổ hợp môn nào? (Ghi rõ trong `eligibility_summary` và `eligibility_criteria.score_note`).
- [ ] Phân loại đúng `application_method`:
  - `auto_on_admission`: Trường tự động xét dựa trên kết quả trúng tuyển/điểm đầu vào, thí sinh không phải nộp đơn xin học bổng riêng.
  - `online_form` / `offline_school_ctsv` / `separate_exam_dossier`: Thí sinh bắt buộc phải nộp hồ sơ riêng (đơn, bài luận, video, giấy hộ nghèo...) hoặc đăng ký thi học bổng đúng hạn.
- [ ] Kiểm tra `open_date` và `deadline_date` đúng định dạng chuẩn `YYYY-MM-DD` (để `null` nếu chưa công bố ngày cụ thể hoặc xét tự động theo đợt nhập học).

### Bước 5: Kiểm tra Kỹ thuật Tự động (Script Validation)
- [ ] Chạy lệnh `python scripts/validate_samples.py` báo **`0 lỗi (PASSED)`**.
- [ ] Nội dung tiếng Việt viết đúng chính tả, rõ ràng, gạch đầu dòng ngắn gọn để hiển thị không bị vỡ giao diện điện thoại.
- [ ] Đã điền tên người kiểm chứng chéo vào `verified_by` và thời gian vào `verified_at`.

---

## 3. Biểu mẫu Ghi nhận Kết quả Kiểm chứng (Dùng khi Review nhóm)

| STT | Mã `slug` | Người nhập | Người kiểm chéo | Nguồn (Cấp 1/2/3) | Khớp Giá trị & Thời hạn | Khớp Điều kiện & Duy trì | Kết luận (`verified` / `need_fix`) | Ghi chú chỉnh sửa |
| :-: | :--- | :---: | :---: | :-: | :-: | :-: | :-: | :--- |
| 1 | `dut-hoc-bong-tan-sinh-vien-tai-nang` | ... | ... | Cấp 1 | [x] | [x] | `verified` | Đã ghi rõ áp dụng năm đầu |
| 2 | `hce-hoc-bong-tan-sinh-vien-diem-thi-thpt` | ... | ... | Cấp 1 | [x] | [x] | `verified` | Đã bổ sung lưu ý không tính điểm ưu tiên |
