# CHECKLIST KIỂM CHỨNG THÔNG TIN HỌC BỔNG (v1.0)

- **Đơn vị ban hành:** Team Data (Lead: Gia Khánh)
- **Nguyên tắc bắt buộc:** Mọi bản ghi trước khi chuyển `review_status` từ `"draft"` sang `"verified"` phải đạt **100% tiêu chí dưới đây** qua kiểm duyệt chéo (**Peer Review 4 mắt** — người nhập không tự duyệt bài của mình).

---

## 1. Phân hạng Nguồn Hợp lệ

- **Cấp 1 (Ưu tiên cao nhất):** PDF Đề án tuyển sinh chính thức của trường, Văn bản Nghị định Nhà nước (VD: Nghị định 116, Nghị định 81/97), Thông báo trên cổng Bộ GD&ĐT (`icd.edu.vn`) / Đại sứ quán.
- **Cấp 2:** Website chính thức của trường (`.edu.vn`), chuyên trang Tuyển sinh / Phòng CTSV, website chính thức của Quỹ học bổng.
- **Cấp 3:** Fanpage có xác thực chính thức của Trường / Đoàn trường / Báo chính thống đồng tổ chức (chỉ dùng khi chưa có bài đăng web).
- **Cấp 4 (CẤM SỬ DỤNG):** Blog tổng hợp trôi nổi, bài đăng không dẫn nguồn gốc hoặc không xác định được năm học áp dụng.

---

## 2. Năm Bước Kiểm chứng Bắt buộc Cho Từng Bản ghi

### Bước 1 — Nguồn gốc & Thời hiệu
- [ ] `source_url` hoạt động tốt, thuộc nguồn Cấp 1–3, trỏ đúng trang tuyển sinh/học bổng của đơn vị cấp.
- [ ] Ghi đúng `academic_year` theo văn bản gốc; nếu trường chưa công bố đề án 2027 cho học bổng thường niên thì bắt buộc đặt `is_recurring = true` và `status = "annual_reference"`.

### Bước 2 — Trường, Khu vực, Khối ngành & Đối tượng
- [ ] Đúng mã tuyển sinh `university_codes` (VD: `BKA`, `DDK`, `DHK`, `YDS`...), đúng `region` và `academic_fields` (`ky_thuat_cong_nghe`, `kinh_te_quan_ly`, `su_pham_giao_duc`, `y_duoc_suc_khoe`, `da_nganh`).
- [ ] Kiểm tra kỹ phạm vi `applicable_majors`: Áp dụng toàn trường (`["ALL"]`) hay chỉ giới hạn ngành đặc thù (VD: Nghị định 116 **chỉ áp dụng ngành đào tạo giáo viên**, không áp dụng ngành ngoài sư phạm tại cùng trường `HNUE`/`DHS`/`HCMUE`).
- [ ] Gắn đúng `target_stage` (`lop_12` nếu cần biết/chuẩn bị hồ sơ trước khi nhập học; `tan_sinh_vien`; `sinh_vien_dai_hoc`).

### Bước 3 — Giá trị & Thời hạn Hưởng
- [ ] Ghi chính xác `duration`: **1 học kỳ**, **1 năm học**, hay **toàn khóa 4–6 năm** (tuyệt đối không ghi "100% học phí" chung chung nếu chỉ miễn học kỳ đầu).
- [ ] Khớp đầy đủ từng mức trong `value_tiers` (nếu chương trình chia nhiều bậc) và đảm bảo `value_min_vnd <= value_max_vnd`.

### Bước 4 — Điều kiện Xét, Duy trì & Cam kết Ràng buộc
- [ ] Kiểm tra quy tắc điểm thi THPT: **có cộng điểm ưu tiên hay không cộng điểm ưu tiên** (`excludes_priority_bonus`).
- [ ] Kiểm tra **Điều kiện duy trì (`renewal_condition`)** đối với học bổng nhiều kỳ/toàn khóa (ngưỡng GPA, tín chỉ, điểm rèn luyện).
- [ ] Kiểm tra **Cam kết sau tốt nghiệp (`obligation_commitment`)**: Có yêu cầu công tác theo phân công hoặc bồi hoàn kinh phí không (đặc biệt lưu ý khối Sư phạm & học bổng đặt hàng)?
- [ ] Phân loại đúng `application_method` (`auto_on_admission` xét tự động vs phải nộp hồ sơ/thi riêng có `deadline_date`).

### Bước 5 — Kiểm tra Tự động bằng Script
- [ ] Chạy `python scripts/validate_samples.py` đạt **`[PASSED] 0 lỗi`**, kiểm tra chính tả tiếng Việt và cập nhật `verified_by`, `verified_at`.
