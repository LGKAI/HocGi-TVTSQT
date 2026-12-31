# BÁO CÁO RESEARCH THỰC TẾ DỮ LIỆU HỌC BỔNG (SPRINT 1)

- **Thực hiện:** Team Data (Lead: Gia Khánh)
- **Phạm vi khảo sát Sprint 1:** **06 Trường Đại học đại diện cho 6 mô hình khác nhau** (vượt chỉ tiêu tối thiểu 5 trường của PM) + **02 nguồn đối chứng mở rộng** (Quỹ xã hội ngoài trường & Du học Hiệp định).
- **Mục tiêu:** Hiểu rõ dữ liệu học bổng ngoài thực tế được công bố dưới những dạng nào, có những điểm gì khác nhau giữa các trường để đề xuất Cấu trúc dữ liệu (Schema) sát thực tế, tránh thiết kế DB/UI xong phải đập đi làm lại.

---

## 1. Bảng Tổng quan 6 Trường Đại học Đã Khảo sát

| STT | Trường Đại học | Loại hình & Khu vực | Nguồn công bố chính | Các nhóm học bổng thực tế đang có tại trường |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Trường ĐH Bách khoa – ĐH Đà Nẵng (DUT)** | Công lập Kỹ thuật trọng điểm (Miền Trung) | Website tuyển sinh (`tuyensinh.dut.udn.vn`), PDF Đề án tuyển sinh, Web Phòng CTSV | 1. Học bổng đầu vào cho HSG Quốc gia / Thủ khoa.<br/>2. Học bổng chính sách Nhà nước / ngành kỹ thuật chiến lược & vi mạch bán dẫn (cấp theo tháng).<br/>3. Học bổng Khuyến khích học tập (KKHT) theo kỳ.<br/>4. Học bổng Doanh nghiệp tài trợ theo khoa (EVN, Nitori...) & Tiếp sức tân SV khó khăn. |
| **2** | **Trường ĐH Kinh tế – ĐH Huế (HCE)** | Công lập Kinh tế (Miền Trung) | Cổng tuyển sinh (`tuyensinh.hce.edu.vn`), Đề án tuyển sinh & mục Học bổng trên `hce.edu.vn` | 1. Học bổng Tân SV theo mốc điểm thi THPT (≥ 27đ miễn 100% HK1; 25đ – <27đ miễn 50% HK1, *không tính điểm ưu tiên*).<br/>2. Học bổng chương trình tiên tiến / tài năng.<br/>3. Học bổng KKHT theo học kỳ.<br/>4. Học bổng Quỹ ngoài phối hợp xét tại trường (VietHope, GrabScholar...). |
| **3** | **Đại học Kinh tế Quốc dân (NEU)** | Công lập tự chủ Top đầu (Hà Nội) | Cổng chính thức (`neu.edu.vn`), Phòng Đào tạo & Phòng CTSV | 1. Học bổng Tài năng đầu vào (điểm cao nhất theo từng phương thức xét tuyển / giải Quốc gia).<br/>2. Học bổng KKHT có quy định chặt về **số tín chỉ tối thiểu từng kỳ**, điểm học phần lần 1 và điểm rèn luyện.<br/>3. Học bổng doanh nghiệp/ngân hàng tài trợ cho tân SV vượt khó & SV xuất sắc. |
| **4** | **Đại học Kinh tế TP.HCM (UEH)** | Công lập đa ngành Top đầu (TP.HCM) | Chuyên trang Tuyển sinh & Chăm sóc người học (`tuyensinh.ueh.edu.vn`, `dsa.ueh.edu.vn`) | 1. Học bổng Tuyển sinh Tân SV chia 3 hạng (Xuất sắc / Toàn phần / Bán phần), ưu tiên thêm cho các ngành Công nghệ – Máy tính.<br/>2. Học bổng Hỗ trợ học tập (dành cho SV hoàn cảnh khó khăn).<br/>3. Học bổng KKHT & Học bổng Rồng Việt / Doanh nghiệp đối tác. |
| **5** | **Trường Đại học FPT** | Tư thục quy mô lớn (Nhiều cơ sở: ĐN, HN, HCM...) | Chuyên trang tuyển sinh (`daihoc.fpt.edu.vn`) | 1. Học bổng Tài năng / Học bổng Học đường (50% – 70% – 100% học phí **toàn khóa 4 năm**).<br/>2. Mở đăng ký sớm ngay cho **học sinh lớp 12** qua hình thức nộp hồ sơ thành tích (văn hóa/nghệ thuật/thể thao/cộng đồng + bài luận/video) hoặc thi học bổng.<br/>3. Kèm điều kiện duy trì hàng năm. |
| **6** | **Trường Đại học VinUni** | Tư thục tinh hoa / Chuẩn quốc tế (Hà Nội) | Chuyên trang Học bổng & Hỗ trợ tài chính (`vinuni.edu.vn`) | 1. Khoản **Tài trợ học phí mặc định 35%** toàn khóa cho mọi SV nhập học.<br/>2. **Học bổng Tài năng (Merit-based)** 50% – 100% (xét hồ sơ toàn diện AACC).<br/>3. **Hỗ trợ tài chính (Financial Aid)** xét theo hoàn cảnh gia đình + học bổng cộng thêm 5% cho nữ sinh khối STEM.<br/>4. Quy định rõ ngưỡng **CGPA duy trì** từng năm (VD: ≥ 2.5 – 3.2/4.0). |

*(Đối chứng mở rộng thêm: **Học bổng Tiếp sức đến trường – Báo Tuổi Trẻ** [áp dụng cho Tân SV khó khăn trúng tuyển bất kỳ trường ĐH/CĐ nào, có đợt xét riêng tại tỉnh Quảng Trị] và **Học bổng Chính phủ Nhật Bản MEXT / Hiệp định trên `icd.edu.vn`** [học bổng du học bậc ĐH cho HS lớp 12 & SV năm nhất, giá trị gồm 100% học phí + sinh hoạt phí bằng ngoại tệ JPY + vé máy bay].)*

---

## 2. Phân tích 6 Điểm Khác biệt Quan trọng Giữa Các Nguồn Dữ liệu Thực tế

Đây là phần kết luận cốt lõi từ quá trình research, giải thích trực tiếp lý do Team Data thiết kế từng trường trong `DATA_DICTIONARY.md`:

### Khác biệt 1: Hình thức công bố dữ liệu rất không đồng nhất
- **Thực tế:** Chỉ một số trường tư thục/tự chủ lớn (`VinUni`, `FPT`, `UEH`) có trang tổng hợp học bổng trình bày đẹp trên web. Phần lớn trường công lập đưa học bổng Tân SV nằm sâu ở mục Chính sách học bổng trong **file PDF Đề án tuyển sinh**, còn học bổng doanh nghiệp/từng kỳ đăng rời rạc dạng **tin thông báo + file PDF scan/ảnh** trên trang Phòng CTSV.
- **Hệ quả thiết kế:** Không nên đầu tư thời gian viết crawler HTML riêng cho từng trường ở giai đoạn đầu; quy trình chuẩn hóa bán tự động trên bảng Staging + kiểm chứng nguồn Cấp 1–2 sẽ nhanh và chính xác hơn nhiều.

### Khác biệt 2: Cách biểu diễn Giá trị Học bổng (1 con số vs Nhiều bậc vs Trợ cấp tháng)
- **Thực tế:**
  - *Dạng % học phí có giới hạn thời gian:* Kinh tế Huế miễn 50% hoặc 100% nhưng **chỉ trong Học kỳ I**; trong khi FPT và VinUni miễn 50%–100% **toàn khóa 4 năm** (chênh lệch giá trị thực tế gấp 8 lần nếu UI chỉ hiện "Học bổng 100%"!).
  - *Dạng tiền mặt một lần vs Trợ cấp hàng tháng:* Học bổng doanh nghiệp tại DUT trao 5–13 triệu/suất/lần; học bổng ngành kỹ thuật chiến lược/bán dẫn lại tính **4,2 – 5,5 triệu/tháng**.
  - *Dạng đa bậc trong cùng 1 chương trình:* Hầu hết học bổng đầu vào và KKHT đều chia 2–4 bậc (Xuất sắc / Toàn phần / Bán phần).
- **Hệ quả thiết kế:** Bắt buộc phải tách rõ 4 thông tin: `value_type` + `value_display_text` + `duration` (1 kỳ / 1 năm / 4 năm) + mảng `value_tiers` (chi tiết từng bậc), đồng thời có `value_min_vnd` / `value_max_vnd` ước tính để bộ lọc khoảng tiền hoạt động thống nhất.

### Khác biệt 3: Thời điểm & Cách thức tiếp cận của Học sinh lớp 12 vs Tân sinh viên
- **Thực tế:**
  - Với trường công lập (`DUT`, `HCE`, `NEU`), học bổng đầu vào đa số là **xét tự động sau khi trúng tuyển nhập học (`auto_on_admission`)** — học sinh lớp 12 xem trước để có động lực đặt nguyện vọng.
  - Với trường tư thục (`FPT`, `VinUni`) hoặc học bổng Du học / Quỹ, học sinh lớp 12 **phải nộp hồ sơ riêng / viết luận / thi học bổng ngay từ học kỳ 1 – học kỳ 2 lớp 12** (trước kỳ thi tốt nghiệp THPT). Nếu đợi thành Tân sinh viên mới tìm thì đã quá hạn!
- **Hệ quả thiết kế:** Trường `target_stage` phải cho phép chọn nhiều giá trị (`["lop_12", "tan_sinh_vien"]`), đồng thời `application_method` và `deadline_date` phải hiển thị nổi bật trên giao diện để cảnh báo những học bổng cần nộp sớm.

### Khác biệt 4: Điều kiện đạt lần đầu vs Điều kiện duy trì qua các năm
- **Thực tế:** Các gói học bổng toàn khóa giá trị hàng trăm triệu đồng (`FPT`, `VinUni`, hoặc suất đặc biệt 4 năm của *Tiếp sức đến trường*) đều kèm điều kiện sinh viên phải giữ mức GPA/rèn luyện nhất định sau mỗi năm học; nếu không đạt sẽ bị tạm dừng hoặc hạ mức học bổng.
- **Hệ quả thiết kế:** Bổ sung trường `renewal_condition` vào Schema (nếu học bổng cấp 1 lần thì để `null`).

### Khác biệt 5: Quy tắc tính điểm và giới hạn theo Ngành học
- **Thực tế:**
  - Nhiều trường (`HCE`, `UEH`) ghi rất rõ: điểm xét học bổng đầu vào là tổng điểm 3 môn thi THPT **không tính điểm ưu tiên khu vực/đối tượng** (khác với điểm đậu đại học có cộng ưu tiên).
  - Một số học bổng hấp dẫn chỉ dành riêng cho **ngành cụ thể** (VD: Kỹ sư tài năng, Bán dẫn tại `DUT`; khối ngành Máy tính/Công nghệ tại `UEH`; cộng thêm 5% cho nữ sinh STEM tại `VinUni`).
- **Hệ quả thiết kế:** Thêm cờ `excludes_priority_bonus` + `score_note` trong `eligibility_criteria`, và trường `applicable_majors` để không gợi ý nhầm học bổng ngành Kỹ thuật cho học sinh chọn ngành Ngôn ngữ/Kinh tế.

### Khác biệt 6: Học bổng gắn với 1 trường vs Học bổng Quỹ độc lập / Du học
- **Thực tế:** Rất nhiều học bổng giá trị cao cho học sinh Quảng Trị (như *Tiếp sức đến trường*, *Vallet*, *Hội Khuyến học*) không thuộc riêng trường ĐH nào, hoặc học bổng doanh nghiệp phối hợp cùng lúc với 5–10 trường ĐH.
- **Hệ quả thiết kế:** Không khóa cứng `1 học bổng = 1 university_id bắt buộc`; dùng `scope` + danh sách `university_codes` (hỗ trợ 1 trường, nhiều trường, `["ALL"]` mọi trường trong nước, hoặc `[]` cho du học).

---

## 3. Ghi chú Chi tiết Từng Trường (Dành cho Thành viên Cập nhật Bổ sung trong Sprint 1)

*(Các thành viên phụ trách từng cụm trường điền thêm link PDF Đề án mới nhất hoặc ảnh chụp thông báo cụ thể vào mục của mình trước 21:00 ngày 01/01 theo mẫu tại `data/raw_notes/school_research_template.md`.)*

- **Cụm 1 (DUT & HCE) — Phụ trách:** `[Điền tên thành viên 1]`
- **Cụm 2 (NEU & UEH) — Phụ trách:** `[Điền tên thành viên 2]`
- **Cụm 3 (ĐH FPT, VinUni & Quỹ đối chứng) — Phụ trách:** `[Điền tên thành viên 3 / Gia Khánh]`
