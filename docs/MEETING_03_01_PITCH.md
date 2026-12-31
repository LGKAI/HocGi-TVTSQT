# KỊCH BẢN TRÌNH BÀY 10 PHÚT — TEAM DATA (CHỦ NHẬT 03/01/2027)

- **Trình bày:** Gia Khánh (Lead Team Data)
- **Mục tiêu:** Trình bày kết quả research hệ thống trên **4 trụ cột nguồn** (ma trận **14 trường ĐH** + **nhóm Quỹ tổ chức độc lập** + **Du học**), đề xuất **Data Schema v1.0 + 20 bản ghi mẫu chính thống + Checklist kiểm chứng**, và chốt thiết kế chung với Team Engineer (Trình) & Team UX (Khánh Ly).
- **Slide trình bày:** [Slide_HocGi_TVTSQT_Sprint1.pdf](Slide_HocGi_TVTSQT_Sprint1.pdf) (đồng bộ trực tiếp trên Canva `Slide HocGi-TVTSQT`).

---

## 1. Phút 0:00 – 3:00 | Kết quả Research Ma trận 14 Trường Đại học
- **Cách lấy mẫu khoa học:** Khảo sát **3 Khu vực (Hà Nội – Huế/Đà Nẵng – TP.HCM) × 4 Khối ngành (Kỹ thuật – Kinh tế – Sư phạm – Y Dược) + 2 Trường Tư thục (`FPT`, `VinUni`) + 5 Quỹ Tổ chức Độc lập tiêu biểu (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường*) + Du học (`MEXT`)**:
  - *Hà Nội:* `HUST`, `NEU`, `HNUE`, `HMU`
  - *Huế / Đà Nẵng:* `DUT`, `HCE`, `DHS`, `Hue-UMP`
  - *TP.HCM:* `HCMUT`, `UEH`, `HCMUE`, `UMP`
  - *Tư thục:* `FPT`, `VinUni`
- **5 phát hiện thực tế bắt buộc phải đưa vào thiết kế Database & UI:**
  1. **Khác biệt lớn theo khối ngành:** Khối **Sư phạm** có chính sách Nghị định 116 (100% học phí + 3,63 triệu/tháng) đi kèm **cam kết công tác ngành giáo dục / bồi hoàn**; khối **Y Dược** đào tạo **6 năm** có miễn giảm 70%–100% chuyên ngành đặc thù (Lao, Tâm thần, Pháp y...); khối **Kỹ thuật** mạnh về quỹ vượt khó nội bộ (*Trần Đại Nghĩa*) & doanh nghiệp theo khoa; khối **Kinh tế** mạnh về học bổng đầu vào theo mốc điểm THPT *không cộng điểm ưu tiên*.
  2. **Cùng "100% học phí" nhưng giá trị chênh gấp 8–12 lần:** Có trường chỉ miễn **1 học kỳ đầu** (`HCE`, `UEH`), có trường miễn **toàn khóa 4–6 năm** (`FPT`, `VinUni`) kèm **điều kiện GPA duy trì hàng năm**.
  3. **Khác biệt thời điểm nộp:** Trường công lập đa số **xét tự động khi nhập học**; trường tư thục/quỹ/du học yêu cầu **học sinh lớp 12 nộp bài luận/thi riêng từ sớm**.
  4. **Nguồn dữ liệu phân mảnh:** Đa số nằm trong PDF Đề án tuyển sinh và tin tức Phòng CTSV -> Sprint đầu chuẩn hóa bán tự động có kiểm chứng sẽ hiệu quả và chính xác hơn viết crawler tự động hàng loạt.
  5. **Quan hệ Trường – Học bổng linh hoạt & Quyền lợi phi tài chính:** Các quỹ độc lập (*VietSeeds, VietHope, Vallet, Lương Văn Can, Tiếp sức đến trường*) không gắn cứng 1 `university_id`, áp dụng đa cấp học (từ lớp 12 đến SV năm 2–4) và có thêm gói **Mentoring 1:1 / đào tạo kỹ năng (`mentoring_ky_nang`)**.

---

## 2. Phút 3:00 – 6:30 | Đề xuất Data Schema v1.0 & Demo 20 Bản ghi Mẫu
*(Mở trực tiếp `docs/DATA_DICTIONARY.md` và bảng `data/samples/scholarships_sample_v1.csv`)*
- **Cấu trúc 6 nhóm trường khoa học:**
  - Hỗ trợ lọc & gợi ý đa chiều theo **Vùng (`region`) × Khối ngành (`academic_fields`) × Đối tượng (`lop_12`, `tan_sinh_vien`, `sinh_vien_dai_hoc`)**.
  - Lưu được chương trình **nhiều bậc thưởng (`value_tiers`)** song song với khoảng tiền quy đổi `value_min_vnd`–`value_max_vnd`.
  - Tách bạch **3 lớp điều kiện**: `eligibility_criteria` (điều kiện đạt) – `renewal_condition` (điều kiện giữ học bổng) – `obligation_commitment` (cam kết phục vụ sau tốt nghiệp).
- **Demo nhanh 4 bản ghi đại diện 4 thái cực:** `HCE` (điểm THPT không ưu tiên, 1 kỳ) – `HNUE` (Nghị định 116 Sư phạm, có cam kết phục vụ) – `FPT/VinUni` (nộp sớm từ lớp 12, toàn khóa có GPA duy trì) – `VietSeeds / Odon Vallet` (quỹ độc lập đa trường, có Mentoring 1:1 hoặc phân bậc THPT/ĐH).

---

## 3. Phút 6:30 – 8:00 | Checklist Kiểm chứng Thông tin 5 Bước
*(Mở `docs/VERIFICATION_CHECKLIST.md` & kết quả chạy `validate_samples.py`)*
- Chỉ dùng nguồn chính thống Cấp 1–3; kiểm duyệt chéo 4 mắt + kiểm tra tự động bằng script Python.
- Xử lý minh bạch các trường chưa ra Đề án 2027 bằng trạng thái `annual_reference` (*"Học bổng thường niên – Tham khảo năm gần nhất"*).

---

## 4. Phút 8:00 – 10:00 | Các Điểm Cần Chốt Chung 3 Team Cho Sprint 2
1. **Với Team Engineer (Trình):** Xin bảng mã `universities` & `majors` hiện có trên `hocgi.vn` để map chuẩn; chốt phương án lưu `value_tiers` & `eligibility_criteria` trong DB.
2. **Với Team UX (Khánh Ly):** Thống nhất bộ tiêu chí lọc/gợi ý ưu tiên (Vùng, Khối ngành, Đối tượng, Loại học bổng, Mức hỗ trợ) và giới hạn ký tự trên Card UI.
3. **Với PM & Cả Ban:** Thống nhất phạm vi thu thập Sprint 2 (mở rộng đầy đủ toàn bộ các gói học bổng của 14 trường trọng điểm + các trường thành viên ĐH Huế/Đà Nẵng + nhóm Quỹ cho HS Quảng Trị).
