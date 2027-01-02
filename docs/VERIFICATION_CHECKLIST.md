# CHECKLIST KIỂM CHỨNG THÔNG TIN HỌC BỔNG (v1.2 — KIẾN TRÚC 2 CỔNG QA)

- **Đơn vị ban hành:** Team Data (**Gia Khánh** – Lead & **Ngọc Sĩ**) — Dự án Học bổng [hocgi.vn](https://hocgi.vn/)
- **Mục tiêu thiết kế:** Tối ưu hóa cho đội ngũ tinh gọn **2 thành viên**: tách biệt hoàn toàn **lỗi kỹ thuật cho máy bắt tự động (Gate 1 — 1 giây)** và **lỗi nghiệp vụ tuyển sinh cho người kiểm chéo 1–1 (Gate 2 — ≤ 90 giây/bản ghi)**.

---

## 1. Cơ chế Đối soát Chéo 1–1 (`Gia Khánh ⇄ Ngọc Sĩ`)

Nguyên tắc bất di bất dịch: **Người thu thập không tự duyệt bản ghi của mình.**

```mermaid
flowchart LR
    A["Người nhập (Gia Khánh hoặc Ngọc Sĩ)"] --> G1["Gate 1: validate_samples.py (0 lỗi kỹ thuật)"]
    G1 --> G2["Gate 2: Đối phương kiểm chéo S-V-C-A trên nguồn gốc"]
    G2 --> P["Đạt 100%: Ghi nhật ký Google Sheets nội bộ & chốt Verification = verified"]
```

- **Lô A (`Gia Khánh` thu thập → `Ngọc Sĩ` kiểm chứng):** Khối Kỹ thuật (`HUST, DUT, HCMUT`), 2 Trường Tư (`FPT, VinUni`), 5 Quỹ độc lập (`VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường`) & Du học (`MEXT`).
- **Lô B (`Ngọc Sĩ` thu thập → `Gia Khánh` kiểm chứng):** Khối Kinh tế (`NEU, HCE, UEH`), Sư phạm (`HNUE, DHS, HCMUE`), Y Dược (`HMU, Hue-UMP, UMP`) & 2 Quỹ (`Nâng bước thủ khoa, Lawrence S. Ting`).

---

## 2. Thang Phân hạng Nguồn Hợp lệ (Chỉ dùng Cấp 1 – 3)

| Cấp | Nguồn hợp lệ | Ví dụ thực tế | Quy tắc |
| :-: | :--- | :--- | :--- |
| **Cấp 1** | Văn bản pháp quy / PDF Đề án tuyển sinh / Trang chủ Quỹ & Cổng Chính phủ | Nghị định 116, PDF Đề án trên `.edu.vn`, `vietseeds.org`, `viethope.org`, `fondationvallet.org`, `lvcfoundation.org.vn`, `icd.edu.vn` | **Căn cứ gốc cao nhất** khi đối chiếu số liệu. |
| **Cấp 2** | Chuyên trang Tuyển sinh / Phòng CTSV trường ĐH / Báo chính thống đồng tổ chức | `tuyensinh.dut.udn.vn`, `tuyensinh.hce.edu.vn`, `tiepsucdentruong.tuoitre.vn`, `tienphong.vn` | Dùng trực tiếp, kiểm tra rõ năm đăng bài. |
| **Cấp 3** | Fanpage chính thức có xác thực của Trường / Đoàn trường / Quỹ học bổng | Fanpage Tuyển sinh tích xanh của trường | Chỉ dùng khi web chưa đăng văn bản; ghi rõ ngày đăng vào cột ghi chú nguồn trên Google Sheets nội bộ. |
| **Cấp 4** | Blog cá nhân, bài tổng hợp trôi nổi không dẫn link gốc / không ghi năm | Các bài "Top học bổng..." copy lại không nguồn | **CẤM TUYỆT ĐỐI.** |

---

## 3. Hai Cổng Kiểm chứng Bắt buộc Cho Mỗi Bản ghi

### Cổng 1 (Automated Gate) — Máy tự động kiểm tra 100%
Chạy lệnh `python scripts/validate_samples.py` bắt buộc báo **`[PASSED] 0 lỗi`** trước khi gửi người kia review:
- [x] Đủ 45 trường (5 nhóm, chuẩn **Data Schema v1.2** khớp khung ERD PM) theo `schemas/scholarship_schema_v1.json`, đúng kiểu dữ liệu và danh mục `enum`.
- [x] Không trùng `id`, nhất quán `university_scope` / `university_codes` và `major_scope` / `major_codes`, thỏa mãn `0 <= value_min_vnd <= value_max_vnd`, `tuition_coverage_pct` trong `0..100`.
- [x] Giới hạn ký tự UI không làm vỡ Card Mobile (`name <= 140`, `value_text <= 110`, `short_description <= 240`).
- [x] Ngày tháng (`open_date`, `close_date`, `rounds`) chuẩn ISO `YYYY-MM-DD`, `source_url` và `apply_url` (nếu khác `null`) đúng giao thức `https://`.
- [x] Nhật ký nội bộ (ai thu thập, ai duyệt chéo, ngày duyệt, phân hạng nguồn) ghi trên Google Sheets nội bộ Team Data; CSDL sản phẩm giữ gọn 1 cột `verification` theo thiết kế PM.

### Cổng 2 (Human Semantic Gate) — Khung Kiểm chứng S-V-C-A (8 tiêu chí trọng tâm)
Người review chéo mở trực tiếp `source_url` và tick đủ **4 nhóm S-V-C-A**:

#### [S] Source & Status — Nguồn gốc & Thời hiệu
- [ ] **S1.** Link `source_url` mở được thực tế (không 404), thuộc Cấp 1–3 và trỏ đúng thông báo của đơn vị cấp.
- [ ] **S2.** Đúng `season` trên văn bản gốc; nếu học bổng thường niên chưa ra thông báo 2027 thì bắt buộc đặt `is_recurring = true` & `status = "annual_reference"` (không để nhầm thành `"open"`).

#### [V] Value & Benefits — Giá trị, Thời hạn & Quyền lợi (Dễ sai lệch nhất)
- [ ] **V1.** Chính xác thời hạn `duration`: phân biệt rạch ròi **1 học kỳ** (`HCE`, `UEH`) với **1 năm học** (`UMP`, `LVC`) và **toàn khóa 4–6 năm** (`FPT`, `VinUni`, `VietSeeds`, `NĐ 116`).
- [ ] **V2.** Đúng tiền tệ gốc `currency` (`VND` / `USD` / `JPY`), khớp đủ các bậc trong `value_tiers` và gắn thẻ `mentoring_ky_nang` nếu quỹ có Mentoring 1:1 / đào tạo kỹ năng (*VietSeeds, VietHope, Lương Văn Can*).

#### [C] Conditions & Obligations — Ba Tầng Điều kiện
- [ ] **C1.** Đúng điều kiện đầu vào & phạm vi hẹp: cờ *không cộng điểm ưu tiên* (`excludes_priority_bonus`); giới hạn ngành/vùng (*NĐ 116 chỉ ngành đào tạo giáo viên; Y đặc thù Lao/Tâm thần/Pháp y; VietSeeds chỉ HN/Huế/TP.HCM; VietHope cụm Huế/TP.HCM/Cần Thơ; Odon Vallet tách bậc THPT & SV năm 2+*).
- [ ] **C2.** Tách đúng **Điều kiện duy trì (`renewal_condition`)** trong lúc học và **Cam kết sau tốt nghiệp (`obligation_commitment`)** (bắt buộc ghi rõ nghĩa vụ công tác / bồi hoàn kinh phí với Nghị định 116 Sư phạm).

#### [A] Application & Dossier — Phương thức Nộp & Hồ sơ Đặc thù
- [ ] **A1.** Đúng `apply_mode`: phân biệt `auto_on_admission` (xét tự động khi trúng tuyển) với nhóm HS lớp 12 / Tân SV phải chủ động nộp đơn, thi hoặc phỏng vấn riêng trước `close_date` (và tách `rounds` nếu có từ 2 đợt nộp trở lên).
- [ ] **A2.** Ghi đủ thành phần hồ sơ đặc thù bắt buộc trong `required_documents` (VD: *Tâm thư viết tay* của *Nâng bước thủ khoa*, bài luận/video của *FPT, VinUni, VietSeeds, Lương Văn Can*), bổ sung `application_steps` từng bước cho nhóm tự nộp đơn và kiểm tra `apply_url` (nếu tách riêng khỏi `source_url`) hoạt động bình thường.

---

## 4. Phân loại Mức độ Lỗi Khi Review (Severity Triage)

- **Lỗi Chặn (`BLOCKER` — Giữ `needs_review` / `unverified`, cấm publish):** Nguồn Cấp 4 hoặc link chết; sai số tiền / % học phí; ghi nhầm `1 học kỳ` thành `toàn khóa`; bỏ sót cam kết bồi hoàn (`obligation_commitment`); gắn nhầm đối tượng hoặc ngành áp dụng.
- **Lỗi Nhẹ (`MINOR` — Người review sửa trực tiếp rồi chốt `verification = verified`):** Lỗi chính tả, câu văn dài dòng, thiếu từ khóa viết tắt tên trường/quỹ trong `keywords`.
