# KẾ HOẠCH TEAM DATA — DỰ ÁN HỌC BỔNG HOCGI.VN

- **Tổ chức:** Tư vấn Tuyển sinh Quảng Trị — Ban Dev (`[TVTS.27] DEV`)
- **Phối hợp 3 Team:**
  - **Team Engineer** (Lead: **Trình**) — Review hiện trạng [hocgi.vn](https://hocgi.vn/), thiết kế Database, API & Suggest Engine
  - **Team Data** (Lead: **Gia Khánh**) — Research nguồn thực tế, thiết kế Data Schema, dữ liệu mẫu, quy trình kiểm chứng & thu thập dữ liệu
  - **Team User Experience / User Experiment** (Lead: **Khánh Ly**) — Research nền tảng học bổng, phỏng vấn người dùng, User Flow & UI/UX
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Nhân sự Team Data:** 3–5 thành viên (Python cơ bản, làm việc bán thời gian)
- **Đối tượng mục tiêu:** Học sinh lớp 12, Tân sinh viên, Sinh viên Đại học
- **Phạm vi dữ liệu (4 trụ cột nguồn):** Trường ĐH Công lập, Trường ĐH Tư thục, **Quỹ học bổng Tổ chức Độc lập** (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting...*) và Học bổng Du học Chính phủ/Hiệp định.

---

## 1. Lộ trình Quản trị Toàn dự án (4 Sprint)

> [!IMPORTANT]
> **Chỉ đạo của PM cho Sprint 1 (tới Chủ Nhật 03/01/2027):** Tập trung 100% vào **Research thực tế và Thiết kế trước — chưa vội implement**. Mục tiêu buổi họp CN (03/01, 10 phút/team) là đối chiếu kết quả của 3 team để **chốt hướng làm chung** rồi mới bước vào triển khai ở Sprint 2.

```mermaid
flowchart LR
    S1["Sprint 1 (Tới 03/01): Research 4 trụ cột, Schema v1.0 & 22 Sample"] --> M1["Meeting 03/01: Chốt DB & UX"]
    M1 --> S2["Sprint 2: Staging, Pipeline & Core Data (80-100 HB)"]
    S2 --> S3["Sprint 3: Mở rộng (140-180 HB) & Suggest Engine"]
    S3 --> S4["Sprint 4: Data QA, Testing thực tế & Go-live"]
```

---

## 2. Kế hoạch Chi tiết Sprint 1 (31/12/2026 – CN 03/01/2027)

### 2.1. Đối chiếu Yêu cầu PM & Đầu ra Cam kết của Team Data

| Yêu cầu của PM cho Team Data | Chỉ tiêu thực hiện của Team Data | Sản phẩm bàn giao | Trạng thái |
| :--- | :--- | :--- | :---: |
| Research học bổng từ **≥ 5 trường**, phân tích dạng dữ liệu & điểm khác nhau | Khảo sát **14 trường ĐH** (3 miền × 4 khối ngành + 2 tư thục) + **7 Quỹ tổ chức độc lập** + **Du học MEXT** | [SPRINT1_RESEARCH_REPORT.md](SPRINT1_RESEARCH_REPORT.md) | Sẵn sàng review |
| Đề xuất **cấu trúc dữ liệu & các trường thông tin** thống nhất với Engineer | Thiết kế **Data Schema v1.0** (6 nhóm trường, ERD gợi ý, Indexing & JSON Schema) | [DATA_DICTIONARY.md](DATA_DICTIONARY.md) & [scholarship_schema_v1.json](../schemas/scholarship_schema_v1.json) | Hoàn thành |
| Chuẩn bị **≥ 10 bản ghi mẫu từ nguồn chính thức** cho Engineer thiết kế DB | **22 bản ghi mẫu chính thống** (14 Trường ĐH + 7 Quỹ độc lập + 1 Du học), chạy script validate `0 lỗi` | [scholarships_sample_v1.json](../data/samples/scholarships_sample_v1.json) & bản `.csv` | Hoàn thành (14 verified / 8 draft rà soát link sâu) |
| Đầu ra **Checklist kiểm chứng thông tin** & trình bày **10 phút ngày CN 03/01** | Checklist 5 bước (4 mắt + Script validate) & Bộ slide 11–12 trang trên Canva + PDF | [VERIFICATION_CHECKLIST.md](VERIFICATION_CHECKLIST.md) & [Slide_HocGi_TVTSQT_Sprint1.pdf](Slide_HocGi_TVTSQT_Sprint1.pdf) | Hoàn thành |
| Cập nhật người phụ trách, deadline & kết quả lên Google Sheets của PM | Phân công 4 cụm khối ngành + Quỹ độc lập (bảng mục 2.3 bên dưới) | [Google Sheets Checklist](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit) | Cần Lead điền tên TV |

### 2.2. Ma trận Lấy mẫu Khoa học (14 Trường ĐH + 7 Quỹ Tổ chức Độc lập + Du học)

| Khu vực \ Nhóm nguồn | Kỹ thuật | Kinh tế | Sư phạm | Y – Dược |
| :--- | :--- | :--- | :--- | :--- |
| **Hà Nội** | **HUST** (`BKA`) | **NEU** (`KHA`) | **HNUE** (`SPH`) | **HMU** (`YHB`) |
| **Huế / Đà Nẵng** | **DUT** (`DDK`) | **HCE** (`DHK`) | **DHS** (`DHS`) | **Hue-UMP** (`DHY`) |
| **TP. Hồ Chí Minh** | **HCMUT** (`QSB`) | **UEH** (`KSA`) | **HCMUE** (`SPS`) | **UMP** (`YDS`) |
| **Tư thục tiêu biểu** | **ĐH FPT** (`FPT`) | **VinUni** (`VIN`) | — | — |
| **Quỹ Tổ chức Độc lập (7 quỹ)** | **VietSeeds** (`vietseeds.org`) • **VietHope VSDP/USP** (`viethope.org`) | **Odon Vallet** (`fondationvallet.org`) • **Lương Văn Can** (`lvcfoundation.org.vn`) | **Tiếp sức đến trường** (`tuoitre.vn`) • **Nâng bước thủ khoa** (`tienphong.vn`) | **Lawrence S. Ting** (`lsts.edu.vn`) *(mở rộng Sprint 2: AmCham, Vingroup, Hội Khuyến học Quảng Trị)* |
| **Du học đối chứng** | **MEXT Nhật Bản** (`vn.emb-japan.go.jp`, `icd.edu.vn`) | *(Mở rộng Sprint 3: GKS Hàn, CSC Trung Quốc, Hiệp định Hungary/Nga...)* | — | — |

### 2.3. Phân công Thành viên (Cập nhật thẳng lên Google Sheets Checklist của PM)

| Task Sprint 1 | Phụ trách gợi ý | Deadline | Đầu ra kiểm tra |
| :--- | :--- | :---: | :--- |
| **Cụm 1 — Kỹ thuật & FPT:** Rà soát nguồn chính thức `HUST`, `DUT`, `HCMUT`, `FPT` & đối chiếu 4 bản ghi mẫu | Thành viên 1 | 21:00 - 01/01 | Link PDF/CTSV sâu + `verified` 4 bản ghi |
| **Cụm 2 — Kinh tế & VinUni:** Rà soát `NEU`, `HCE`, `UEH`, `VinUni` & đối chiếu 4 bản ghi mẫu | Thành viên 2 | 21:00 - 01/01 | Link PDF/CTSV sâu + `verified` 4 bản ghi |
| **Cụm 3 — Sư phạm 3 miền:** Rà soát `HNUE`, `DHS`, `HCMUE` (Nghị định 116 & học bổng trường) + 3 bản ghi mẫu | Thành viên 3 | 21:00 - 01/01 | Link hướng dẫn NĐ 116 + `verified` 3 bản ghi |
| **Cụm 4 — Y Dược 3 miền & Quỹ Độc lập:** Rà soát `HMU`, `Hue-UMP`, `UMP` + 7 Quỹ độc lập (*VietSeeds, VietHope, Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting*) + Du học | Thành viên 4 / Gia Khánh | 21:00 - 01/01 | `verified` toàn bộ nhóm Y Dược, 7 Quỹ & Du học |
| **Kiểm duyệt chéo 4 mắt & Chốt Schema:** Kiểm tra 22 sample theo Checklist, chạy `validate_samples.py`, gửi trước cho Trình & Khánh Ly | **Gia Khánh** + Cả team | 21:00 - 02/01 | 22/22 `verified`, `0 lỗi` validate |
| **Trình bày Sprint 1 (10 phút):** Báo cáo bằng Slide PDF/Canva & chốt hướng chung 3 team | **Gia Khánh (Lead)** | CN - 03/01 | Chốt DB Schema, Bộ lọc UX & phạm vi Sprint 2 |

---

## 3. Kế hoạch Kỹ thuật Chi tiết Sprint 2 – Sprint 4 (Sau Meeting 03/01)

### Sprint 2 (Tuần 2): Hạ tầng Staging, Pipeline Bán tự động & Core Data Tier 1 (80–100 học bổng)
- **Đầu việc 1 — Khớp kỹ thuật với Team Engineer (Trình):**
  - Chốt Schema chính thức `v1.1` khớp ERD Database của Engineer; nhận file export danh mục `university_id` và `major_id` hiện hành trên `hocgi.vn`.
  - Thống nhất hợp đồng đẩy dữ liệu (**Bulk Upsert JSON theo `slug`** để cập nhật nhiều lần không bị trùng bản ghi).
- **Đầu việc 2 — Dựng Hạ tầng Data nhẹ (Hybrid 80/20 cho Python cơ bản):**
  - **Staging:** Google Sheets phân tab (`Uni_Tier1`, `Uni_Tier2`, `External_Funds`, `Study_Abroad`, `QA_Log`) có sẵn Data Validation dropdown.
  - **Tooling Python:** Viết `extract_ai.py` (nhận URL / PDF Đề án / ảnh chụp thông báo -> gọi LLM Structured Output xuất JSON đúng Schema) và nâng cấp `validate_samples.py` (kiểm tra Schema + check HTTP 200 link sống + check trùng lặp `rapidfuzz` + kiểm tra khớp `university_id`).
- **Đầu việc 3 — Thu thập Core Data Tier 1 (Mục tiêu: 80–100 học bổng đã `verified`):**
  - Khai thác toàn bộ các chương trình học bổng của **14 trường ma trận** + mở rộng thêm các trường thành viên ĐH Huế, ĐH Đà Nẵng + toàn bộ **nhóm Quỹ tổ chức độc lập & Quỹ địa phương Quảng Trị** (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting, AmCham, Vingroup/VinIF, Hội Khuyến học Quảng Trị*).
  - Test thông luồng Bulk Upsert lên Staging Database cùng Team Engineer.

### Sprint 3 (Tuần 3): Mở rộng Độ phủ (140–180 học bổng) & Thiết kế Logic Gợi ý (Suggest Engine)
- **Đầu việc 1 — Mở rộng dữ liệu Tier 2 & Du học:**
  - Bổ sung 15–20 trường ĐH trọng điểm tiếp theo (ĐHQG HN, ĐHQG TP.HCM, FTU, PTIT, ĐH Cần Thơ, ĐH Vinh, RMIT, BUV...) và **10–15 học bổng Du học Chính phủ/Hiệp định** (nguồn `icd.edu.vn`, Đại sứ quán: MEXT, GKS, CSC, Stipendium Hungaricum, ASEAN...).
- **Đầu việc 2 — Chuẩn hóa Logic Gợi ý Học bổng Phù hợp (Suggest Engine 2 tầng):**
  - Dựa trên kết quả phỏng vấn người dùng của **Team UX (Khánh Ly)**, chuẩn hóa bộ 5 nhóm input hồ sơ người dùng (Giai đoạn học, Phạm vi Trong nước/Du học, Khu vực & Khối ngành/Trường, Điểm/GPA/Ngoại ngữ, Hoàn cảnh/Quê Quảng Trị).
  - Bàn giao đặc tả thuật toán Matching 2 tầng cho Team Engineer:
    - **Tầng 1 (Hard Filter):** Lọc theo `target_stage`, `scope`, giới hạn địa bàn (`allowed_provinces`) và cờ `requires_financial_need`.
    - **Tầng 2 (Weighted Scoring 100 điểm + Explainability):** Trường/Vùng (25đ) + Khối ngành (20đ) + Học lực/Điểm/HSG (25đ) + Ngoại ngữ (15đ) + Khu vực/Hoàn cảnh/Kỹ năng (15đ) + Điểm thưởng trạng thái `open` (+5đ); sinh tự động 2–3 nhãn lý do gợi ý và cơ chế **Cold-start Fallback** chống màn hình 0 kết quả.
- **Đầu việc 3 — Kiểm thử tích hợp bằng 15 Hồ sơ giả lập (Test Personas):** Test đầy đủ các chân dung thực tế (HS lớp 12 Quảng Trị điểm 25.5, HS lớp 12 vượt khó tìm quỹ VietSeeds/Tiếp sức, SV năm 2 KHTN tìm Odon Vallet, HS lớp 12 tìm du học MEXT...).

### Sprint 4 (Tuần 4): Data QA Toàn diện, Testing Nghiệp vụ & Go-live
- Kiểm thử hiển thị trên Mobile/Desktop cùng UX & Engineer (đảm bảo không vỡ thẻ với `value_tiers`, nhãn `annual_reference`, nhãn `obligation_commitment`).
- Testing nội bộ chương trình cùng anh/chị tư vấn viên TVTS Quảng Trị để chuẩn hóa tính chính xác nghiệp vụ tuyển sinh.
- Chạy Link Health Check & Auto-Validator lần cuối trước Deploy; bàn giao lịch cập nhật định kỳ theo 2 mùa cao điểm (**Tháng 3–5** khi ra Đề án tuyển sinh 2027 & **Tháng 8–9** khi mở đợt quỹ học bổng Tân SV).

---

## 4. Quản trị Rủi ro & Kế hoạch Cắt giảm An toàn (De-scope Plan)

| Rủi ro | Biện pháp kiểm soát |
| :--- | :--- |
| Website trường ĐH phân mảnh, đăng PDF scan hoặc ảnh trên Fanpage | Không viết crawler HTML riêng từng trang; dùng quy trình **Hybrid (AI Multimodal Extractor + Google Sheets Staging + Peer Review 4 mắt)**. |
| Trường chưa công bố Đề án tuyển sinh 2027 vào dịp đầu năm | Dùng nguồn chính thức năm gần nhất cho học bổng thường niên, gắn `status = "annual_reference"` kèm năm tham khảo và link gốc minh bạch. |
| Chậm tiến độ cuối Sprint 2 (> 25%) do thành viên bận thi | Kích hoạt cắt giảm theo thứ tự: (1) Giữ nguyên chất lượng 14 trường lõi & toàn bộ nhóm Quỹ độc lập; (2) Thu gọn Du học xuống 5–8 chương trình lớn nhất; (3) Chốt ngưỡng Hard Floor 100 học bổng sạch cho MVP. |
