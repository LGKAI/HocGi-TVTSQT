# CHECKLIST KIỂM CHỨNG THÔNG TIN HỌC BỔNG (v1.0)

- **Đơn vị ban hành:** Team Data (Lead: Gia Khánh) — Dự án Học bổng [hocgi.vn](https://hocgi.vn/)
- **Nguyên tắc bắt buộc:** Mọi bản ghi (Trường ĐH, Quỹ tổ chức độc lập, Chính sách Nhà nước hay Du học) trước khi chuyển `review_status` sang `"verified"` phải đạt **100% tiêu chí** qua **Peer Review 4 mắt** (người nhập không tự duyệt) + chạy script validate `0 lỗi`.

---

## 1. Phân hạng Độ tin cậy Nguồn (Source Trust Hierarchy)

- **Cấp 1 (Ưu tiên cao nhất):** PDF Đề án tuyển sinh chính thức của trường, Văn bản Nghị định Nhà nước (NĐ 116, NĐ 81/97), Trang chủ chính thức của Quỹ học bổng (`vietseeds.org`, `viethope.org`, `fondationvallet.org`, `lvcfoundation.org.vn`, `tiepsucdentruong.tuoitre.vn`, `lsts.edu.vn`), Cổng Bộ GD&ĐT (`icd.edu.vn`) & Đại sứ quán.
- **Cấp 2:** Website chính thức của trường (`.edu.vn`), chuyên trang Tuyển sinh / Phòng CTSV, báo chính thống đồng tổ chức (*Báo Tuổi Trẻ*, *Báo Tiền Phong*).
- **Cấp 3:** Fanpage có dấu xác thực của Trường / Đoàn trường / Quỹ học bổng (chỉ dùng khi chưa có bản tin web, ghi rõ ngày đăng vào `verification_notes`).
- **Cấp 4 (CẤM):** Blog tổng hợp trôi nổi, bài viết không có link thông báo gốc hoặc không xác định được năm áp dụng.

---

## 2. Quy trình Kiểm chứng 5 Bước Bắt buộc Cho Mỗi Bản ghi

### Bước 1 — Nguồn gốc, Thời hiệu & Năm học
- [ ] `source_url` hoạt động bình thường, thuộc nguồn Cấp 1–3, đúng đơn vị tài trợ.
- [ ] Điền đúng `academic_year` theo văn bản nguồn; nếu chương trình thường niên chưa ra thông báo năm 2027 thì bắt buộc đặt `is_recurring = true` và `status = "annual_reference"` (không gắn nhầm thành `"open"` khi chưa mở đơn).

### Bước 2 — Phạm vi, Trường / Khu vực & Đối tượng
- [ ] Đúng `scope` (`domestic_university` / `domestic_external_fund` / `study_abroad`), đúng `university_codes` (mã Bộ GD&ĐT như `BKA`, `DDK`, `YDS`, hoặc `["ALL"]` cho Quỹ độc lập, `[]` cho Du học), đúng `region` và `academic_fields`.
- [ ] **Kiểm tra phạm vi đặc thù của Quỹ độc lập & Ngành hẹp:**
  - *Nghị định 116:* Chỉ áp dụng nhóm **ngành đào tạo giáo viên**, không áp dụng ngành ngoài sư phạm tại cùng trường.
  - *VietSeeds:* Ghi rõ chỉ áp dụng tân SV nhập học tại **Hà Nội, Huế, TP.HCM**.
  - *VietHope (VSDP):* Ghi rõ áp dụng cụm trường đối tác tại **Huế, TP.HCM, Cần Thơ**.
  - *Odon Vallet:* Gắn đúng cả 2 bậc `thpt_lop_12` (15 triệu) và `dai_hoc` từ năm 2 (29–34 triệu).
- [ ] Gắn đúng `target_stage` (`lop_12`, `tan_sinh_vien`, `sinh_vien_dai_hoc`).

### Bước 3 — Giá trị, Tiền tệ, Thời hạn & Quyền lợi Phi tài chính
- [ ] Ghi rõ `duration`: **1 học kỳ**, **1 năm học**, hay **toàn khóa 4–6 năm** (không ghi "100% học phí" chung chung khi chỉ miễn học kỳ I).
- [ ] Giữ nguyên tiền tệ gốc trong `currency` (`VND`, `USD`, `JPY`...) và quy đổi ước lượng hợp lý sang `value_min_vnd <= value_max_vnd` để phục vụ sắp xếp/lọc.
- [ ] Khớp đầy đủ từng bậc thưởng trong `value_tiers` và gắn đủ `benefits` (đặc biệt thẻ **`mentoring_ky_nang`** cho các quỹ có Mentoring 1:1 / đào tạo kỹ năng như *VietSeeds, VietHope, Lương Văn Can*).

### Bước 4 — Điều kiện Xét, Điều kiện Duy trì, Cam kết & Hồ sơ Đặc thù
- [ ] Kiểm tra điểm thi THPT: có cộng điểm ưu tiên hay **không cộng điểm ưu tiên** (`excludes_priority_bonus`).
- [ ] Kiểm tra **Điều kiện duy trì (`renewal_condition`)** đối với học bổng nhiều kỳ/toàn khóa (GPA, tín chỉ, tham gia chương trình Mentoring).
- [ ] Kiểm tra **Cam kết sau tốt nghiệp (`obligation_commitment`)**: Bắt buộc ghi rõ nghĩa vụ công tác / bồi hoàn nếu có (VD: Nghị định 116 Sư phạm); ghi `null` nếu không ràng buộc.
- [ ] Kiểm tra `application_method` và **hồ sơ đặc thù** trong `required_documents` (VD: *Tâm thư viết tay* của *Nâng bước thủ khoa*, bài luận/video của *ĐH FPT*, *VietSeeds*, *Lương Văn Can*).

### Bước 5 — Kiểm tra Kỹ thuật Tự động
- [ ] Chạy `python scripts/validate_samples.py` đạt **`[PASSED] 0 lỗi`**, rà soát chính tả tiếng Việt, cập nhật tên người kiểm chéo (`verified_by`) và ngày duyệt (`verified_at`).
