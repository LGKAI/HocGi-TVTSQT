# KẾ HOẠCH TEAM DATA — DỰ ÁN HỌC BỔNG HOCGI.VN

- **Tổ chức:** Tư vấn Tuyển sinh Quảng Trị — Ban Dev (`[TVTS.27] DEV`)
- **Cơ cấu Phối hợp 3 Team (Ban Dev):**
  - **Team Engineer** — Lead: **Tiến Trình** (Review hiện trạng [hocgi.vn](https://hocgi.vn/), thiết kế Database, API & Suggest Engine)
  - **Team Data** — Lead: **Gia Khánh** | Thành viên: **Ngọc Sĩ** (Research nguồn thực tế, thiết kế Data Schema, dữ liệu mẫu, quy trình kiểm chứng & thu thập dữ liệu)
  - **Team User Experience / User Experiment** — Lead: **Khánh Ly** (Research nền tảng học bổng, phỏng vấn người dùng, User Flow & UI/UX)
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Quy mô Team Data:** **02 thành viên** (**Gia Khánh** & **Ngọc Sĩ** — nền tảng Python, vận hành mô hình đối xứng 1–1 & tự động hóa AI)
- **Đối tượng mục tiêu:** Học sinh lớp 12, Tân sinh viên, Sinh viên Đại học
- **Phạm vi dữ liệu (4 trụ cột nguồn):** Trường ĐH Công lập, Trường ĐH Tư thục, **Quỹ học bổng Tổ chức Độc lập** (*VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting...*) và Học bổng Du học Chính phủ/Hiệp định.

---

## 1. Lộ trình Quản trị Toàn dự án (4 Sprint — Tối ưu cho Team 2 Người)

> [!IMPORTANT]
> **Nguyên tắc Sprint 1 (tới Chủ Nhật 03/01/2027):** Tập trung 100% vào **Research thực tế và Thiết kế trước — chưa vội implement**. Với quy mô tinh gọn **2 thành viên (Gia Khánh & Ngọc Sĩ)**, chiến lược xuyên suốt của Team Data là **chuẩn hóa Schema thật chặt ở Sprint 1**, sau đó dùng **AI Multimodal Extractor + Auto-Validator** ở Sprint 2–3 để giảm 70% công nhập liệu thủ công và duy trì **kiểm chứng chéo 1–1 (4 mắt)** trên 100% bản ghi.

```mermaid
flowchart LR
    S1["Sprint 1 (Tới 03/01): Research 4 trụ cột, Schema v1.0 & 22 Sample"] --> M1["Meeting 03/01: Chốt DB & UX"]
    M1 --> S2["Sprint 2: Staging, AI Extractor & Core Data (60-80 HB)"]
    S2 --> S3["Sprint 3: Mở rộng (100-140 HB) & Suggest Engine"]
    S3 --> S4["Sprint 4: Data QA, Testing thực tế & Go-live"]
```

---

## 2. Kế hoạch Chi tiết Sprint 1 (Tới Chủ Nhật 03/01/2027)

### 2.1. Đối chiếu Yêu cầu PM & Đầu ra Cam kết của Team Data

| Yêu cầu của PM cho Team Data | Kết quả thực hiện của Gia Khánh & Ngọc Sĩ | Sản phẩm bàn giao | Trạng thái |
| :--- | :--- | :--- | :---: |
| Research học bổng từ **≥ 5 trường**, phân tích dạng dữ liệu & điểm khác nhau | Khảo sát **14 trường ĐH** (3 miền × 4 khối ngành + 2 tư thục) + **7 Quỹ tổ chức độc lập** + **Du học MEXT** | [SPRINT1_RESEARCH_REPORT.md](SPRINT1_RESEARCH_REPORT.md) | Hoàn thành |
| Đề xuất **cấu trúc dữ liệu & các trường thông tin** thống nhất với Engineer | Thiết kế **Data Schema v1.0** (44 trường chia 6 nhóm), ERD 3 bảng lõi + 2 bảng phụ, Indexing & Prototype SQL chạy thật (`SCHOLARSHIPS` trên SSMS 20) | [DATA_DICTIONARY.md](DATA_DICTIONARY.md), [scholarship_schema_v1.json](../schemas/scholarship_schema_v1.json) & [scholarships_ssms.sql](../database/scholarships_ssms.sql) | Hoàn thành 100% |
| Chuẩn bị **≥ 10 bản ghi mẫu từ nguồn chính thức** cho Engineer thiết kế DB | **22/22 bản ghi mẫu chính thống đã kiểm chứng chéo (`100% verified`, `0 lỗi`)** (14 ĐH + 7 Quỹ độc lập + 1 Du học) | [scholarships_sample_v1.json](../data/samples/scholarships_sample_v1.json) & bản `.csv` | Hoàn thành 100% |
| Đầu ra **Checklist kiểm chứng thông tin** & trình bày **10 phút ngày CN 03/01** | Checklist 2 cổng (**Auto-Gate + S-V-C-A 4 mắt**) & Bộ slide 12 trang (Sơ đồ kiến trúc High-DPI + 14 ảnh ĐH) | [VERIFICATION_CHECKLIST.md](VERIFICATION_CHECKLIST.md) & [Slide_HocGi_TVTSQT_Sprint1.pdf](Slide_HocGi_TVTSQT_Sprint1.pdf) | Hoàn thành 100% |
| Cập nhật người phụ trách, deadline & kết quả lên Google Sheets của PM | Phân công chi tiết Lô A (11 mẫu) & Lô B (11 mẫu) giữa **Gia Khánh** & **Ngọc Sĩ** khớp Giai đoạn 2 | [Google Sheets Checklist](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit) | Sẵn sàng điền (Mục 2.3) |

### 2.2. Ma trận Lấy mẫu Khoa học (14 Trường ĐH + 7 Quỹ Tổ chức Độc lập + Du học)

| Khu vực \ Nhóm nguồn | Kỹ thuật | Kinh tế | Sư phạm | Y – Dược |
| :--- | :--- | :--- | :--- | :--- |
| **Hà Nội** | **HUST** (`BKA`) | **NEU** (`KHA`) | **HNUE** (`SPH`) | **HMU** (`YHB`) |
| **Huế / Đà Nẵng** | **DUT** (`DDK`) | **HCE** (`DHK`) | **DHS** (`DHS`) | **Hue-UMP** (`DHY`) |
| **TP. Hồ Chí Minh** | **HCMUT** (`QSB`) | **UEH** (`KSA`) | **HCMUE** (`SPS`) | **UMP** (`YDS`) |
| **Tư thục tiêu biểu** | **ĐH FPT** (`FPT`) | **VinUni** (`VIN`) | — | — |
| **Quỹ Tổ chức Độc lập (7 quỹ)** | **VietSeeds** (`vietseeds.org`) • **VietHope VSDP/USP** (`viethope.org`) | **Odon Vallet** (`fondationvallet.org`) • **Lương Văn Can** (`lvcfoundation.org.vn`) | **Tiếp sức đến trường** (`tuoitre.vn`) • **Nâng bước thủ khoa** (`tienphong.vn`) | **Lawrence S. Ting** (`lsts.edu.vn`) *(mở rộng Sprint 2: AmCham, Vingroup, Hội Khuyến học Quảng Trị)* |
| **Du học đối chứng** | **MEXT Nhật Bản** (`vn.emb-japan.go.jp`, `icd.edu.vn`) | *(Mở rộng Sprint 3: GKS Hàn, CSC Trung Quốc, Hiệp định Hungary/Nga...)* | — | — |

### 2.3. Phân công Đối xứng 2 Thành viên (`Gia Khánh` & `Ngọc Sĩ`) — Dùng để Điền Google Sheets của PM

| STT | Hạng mục công việc (Task Sprint 1) | Người phụ trách | Người review chéo | Deadline | Link kết quả bàn giao |
| :-: | :--- | :---: | :---: | :---: | :--- |
| **1** | Research & chuẩn hóa **Lô A (11 học bổng)**: Kỹ thuật (`HUST, DUT, HCMUT`), Tư thục (`ĐH FPT, VinUni`), 5 Quỹ độc lập (`VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường`) & Du học (`MEXT Nhật Bản`) | **Gia Khánh** | **Ngọc Sĩ** | 01/01/2027 | `docs/SPRINT1_RESEARCH_REPORT.md` & `data/samples/scholarships_sample_v1.json` (`11/11 verified`) |
| **2** | Research & chuẩn hóa **Lô B (11 học bổng)**: Kinh tế (`NEU, HCE, UEH`), Sư phạm (`HNUE, DHS, HCMUE`), Y Dược (`HMU, Hue-UMP, UMP`) & 2 Quỹ độc lập (`Nâng bước thủ khoa, Lawrence S. Ting`) | **Ngọc Sĩ** | **Gia Khánh** | 02/01/2027 | `docs/SPRINT1_RESEARCH_REPORT.md` & `data/samples/scholarships_sample_v1.json` (`11/11 verified`) |
| **3** | Thiết kế Data Schema v1.0 (44 trường / 6 nhóm), đề xuất ERD N–N, Indexing, Prototype SQL (`SCHOLARSHIPS` trên SSMS 20) & script `validate_samples.py` | **Gia Khánh** | **Ngọc Sĩ** | 02/01/2027 | `docs/DATA_DICTIONARY.md`, `schemas/scholarship_schema_v1.json`, `database/scholarships_ssms.sql`, `scripts/validate_samples.py` |
| **4** | Xây dựng Checklist kiểm chứng 2 cổng (Auto-Gate & S-V-C-A) và hoàn tất kiểm duyệt chéo 4 mắt toàn bộ **22/22 bản ghi mẫu (`100% verified`, `0 lỗi`)** | **Ngọc Sĩ** & **Gia Khánh** | Đối soát 1–1 | 02/01/2027 | `docs/VERIFICATION_CHECKLIST.md` & `data/samples/scholarships_sample_v1.csv` |
| **5** | Hoàn thiện Slide báo cáo 12 trang (Sơ đồ ERD/Pipeline/Suggest + 14 ảnh trường ĐH), gửi trước Schema/Sample cho **Tiến Trình** & **Khánh Ly** | **Gia Khánh** & **Ngọc Sĩ** | Cả team | 03/01/2027 | `docs/Slide_HocGi_TVTSQT_Sprint1.pdf` |

---

## 3. Kế hoạch Kỹ thuật Toàn trình Sprint 2 – Sprint 4 (Vừa sức & Khả thi cho 2 Thành viên)

### Sprint 2 (Tuần 2): Hạ tầng Bán tự động & Core Data Tier 1 (Mục tiêu: 60 – 80 Học bổng sạch)
- **Khớp kỹ thuật với Team Engineer (Tiến Trình):** Nhận bảng export `universities` & `majors` hiện có trên `hocgi.vn`; chốt Schema `v1.1` và giao thức **Bulk Upsert JSON theo `slug`**.
- **Dựng Pipeline giảm tải cho team 2 người:**
  - **Gia Khánh:** Viết `extract_ai.py` (đưa URL / PDF Đề án / ảnh thông báo qua LLM Structured Output -> sinh nháp JSON đúng 44 trường) + nâng cấp `validate_samples.py` (check HTTP 200 & chống trùng `rapidfuzz`).
  - **Ngọc Sĩ:** Thiết lập Google Sheets Staging có Data Validation dropdown và danh mục nguồn `seed_sources.csv`.
- **Thu thập & Kiểm duyệt 1–1 (`Gia Khánh ⇄ Ngọc Sĩ`):** Khai thác trọn bộ học bổng của 14 trường ma trận + các trường thành viên ĐH Huế, ĐH Đà Nẵng + toàn bộ nhóm Quỹ độc lập & Quỹ địa phương Quảng Trị; test đẩy dữ liệu thật lên Staging DB.

### Sprint 3 (Tuần 3): Mở rộng Độ phủ (100 – 140 Học bổng) & Logic Gợi ý (Suggest Engine)
- **Mở rộng nguồn có chọn lọc:** Bổ sung 10–15 trường ĐH quan tâm cao tiếp theo (FTU, PTIT, ĐHQG HN/TP.HCM, ĐH Vinh, ĐH Cần Thơ, RMIT...) + **10–12 học bổng Du học Chính phủ/Hiệp định** (`icd.edu.vn`: MEXT, GKS, CSC, Hungary...).
- **Triển khai Suggest Engine 2 tầng cùng Tiến Trình & Khánh Ly:**
  - **Tầng 1 (Hard Filter):** Lọc cứng theo `target_stage` (Lớp 12 / Tân SV / SV ĐH), `scope` (Trong nước / Du học), `allowed_provinces` và `requires_financial_need`.
  - **Tầng 2 (Weighted Scoring 100 điểm):** Trường/Vùng (`25đ`) + Khối ngành (`20đ`) + Điểm/GPA/HSG (`25đ`) + Ngoại ngữ (`15đ`) + Hoàn cảnh/Quảng Trị (`15đ`) + Freshness `open` (`+5đ`), sinh tự động 2–3 nhãn lý do phù hợp và cơ chế **Cold-start Fallback** chống màn hình 0 kết quả.
- **Kiểm thử bằng 15 Hồ sơ giả lập (Test Personas)** thực tế của học sinh, sinh viên Quảng Trị.

### Sprint 4 (Tuần 4): Data QA Toàn diện, Testing Nghiệp vụ & Go-live
- Kiểm tra hiển thị thực tế trên Mobile/Desktop cùng **Khánh Ly (UX)** và **Tiến Trình (Engineer)** (thẻ `value_tiers`, nhãn `annual_reference`, cảnh báo cam kết `obligation_commitment`).
- Phối hợp các anh/chị tư vấn viên TVTS Quảng Trị rà soát độ chính xác nghiệp vụ tuyển sinh.
- Chạy Link Health Check 100% trước khi Go-live và bàn giao lịch cập nhật 2 mùa cao điểm (**Tháng 3–5** khi các trường công bố Đề án 2027 & **Tháng 8–9** mùa học bổng Tân SV).

---

## 4. Quản trị Rủi ro & Ngưỡng Cắt giảm An toàn (De-scope cho Team 2 Người)

| Rủi ro | Giải pháp kiểm soát thực tế |
| :--- | :--- |
| Khối lượng nhập liệu quá tải với nhân sự 2 người | Không viết crawler HTML riêng cho từng web trường; dùng **AI Multimodal Extractor** bóc tách nhanh từ PDF/Ảnh kết hợp kiểm chứng chéo 1–1 (≤ 90 giây/bản ghi theo Checklist S-V-C-A). |
| Trường chưa công bố Đề án tuyển sinh 2027 dịp đầu năm | Sử dụng số liệu chính thống năm gần nhất cho học bổng thường niên, gắn `status = "annual_reference"` kèm năm nguồn và link gốc minh bạch. |
| Thành viên vướng lịch thi, tiến độ cuối Sprint 2 chậm > 25% | Giữ cứng chất lượng **Hard Floor: 80 – 100 học bổng** (ưu tiên 100% cho cụm Huế/Đà Nẵng, 14 trường lõi và toàn bộ nhóm Quỹ độc lập/Quảng Trị; thu gọn nhóm Du học còn 5–8 chương trình tiêu biểu nhất). |
