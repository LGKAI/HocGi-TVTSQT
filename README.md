# HocGi.vn — Module Dữ liệu Học bổng (Team Data)

Kho lưu trữ kết quả Research, Thiết kế Cấu trúc Dữ liệu (Schema), Bộ Dữ liệu Mẫu và Quy trình Kiểm chứng của **Team Data (`[TVTS.27] DEV`)** cho dự án Học bổng trên [**hocgi.vn**](https://hocgi.vn/).

- **Nhân sự Team Data (2 thành viên):** **Gia Khánh** (Lead) & **Ngọc Sĩ**
- **Phối hợp Ban Dev:** Team Engineer (Lead: **Tiến Trình**) & Team UX / User Experiment (Lead: **Khánh Ly**)
- **Website sản phẩm:** [hocgi.vn](https://hocgi.vn/)
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Slide báo cáo Sprint 1 (03/01):** [Bản PDF (`docs/SLIDE_SPRINT1.pdf`)](docs/SLIDE_SPRINT1.pdf)
- **Lược đồ CSDL thực tế (SSMS 20):** [database/db_diagram.png](database/db_diagram.png) & [database/scholarships_ssms.sql](database/scholarships_ssms.sql)

---

## 1. Cấu trúc Thư mục

```text
HocGi-TVTSQT/
├── README.md                                 # Hướng dẫn nhanh & quy trình làm việc của Team Data
├── docs/
│   ├── PLAN_TEAM_DATA.md                     # Kế hoạch toàn trình Sprint 1 -> Sprint 4 (tối ưu cho team 2 người)
│   ├── SPRINT1_RESEARCH_REPORT.md            # [Đầu ra Sprint 1] Báo cáo khảo sát 14 trường ĐH + 7 Quỹ độc lập + Du học
│   ├── DATA_DICTIONARY.md                    # [Đầu ra Sprint 1] Đặc tả Schema v1.0, ERD & Indexing cho Team Engineer
│   ├── VERIFICATION_CHECKLIST.md             # [Đầu ra Sprint 1] Checklist kiểm chứng 2 cổng (Auto-Gate & S-V-C-A 4 mắt)
│   └── SLIDE_SPRINT1.pdf                     # Bản PDF bộ slide báo cáo Sprint 1 (15 trang, xuất từ Canva)
├── schemas/
│   └── scholarship_schema_v1.json            # JSON Schema chuẩn hóa cấu trúc học bổng (v1.0 - 44 trường / 6 nhóm)
├── database/
│   ├── scholarships_ssms.sql                 # Prototype T-SQL (SSMS 20): tạo CSDL SCHOLARSHIPS, 5 bảng N–N (comment tiếng Việt) & nạp 22 mẫu Verified
│   └── db_diagram.png                        # Ảnh chụp Lược đồ Quan hệ thực tế 5 bảng từ SSMS 20 (CSDL SCHOLARSHIPS)
├── data/
│   ├── raw_notes/
│   │   └── school_research_template.md       # Phiếu ghi chép khảo sát dùng chung cho Trường ĐH & Quỹ độc lập
│   └── samples/
│       ├── scholarships_sample_v1.json       # [Đầu ra Sprint 1] 22/22 bản ghi mẫu đã kiểm chứng 100% (14 ĐH + 7 Quỹ + 1 Du học)
│       └── scholarships_sample_v1.csv        # Bảng phẳng UTF-8 tự động sinh ra để mở Excel / Google Sheets
└── scripts/
    └── validate_samples.py                   # Script Python chuẩn kiểm tra hợp lệ dữ liệu, thống kê & xuất CSV
```

---

## 2. Chạy Kiểm tra Tự động (Gate 1 — Không cần cài thư viện ngoài)

Chỉ cần **Python 3.9+**, chạy tại thư mục gốc dự án:

```powershell
python scripts/validate_samples.py
```

Script tự động kiểm tra toàn bộ **22 bản ghi mẫu** theo `schemas/scholarship_schema_v1.json`, in bảng thống kê độ phủ theo Khu vực / Khối ngành / Phạm vi / Đối tượng và đồng bộ ra `data/samples/scholarships_sample_v1.csv`.

### Chạy Prototype CSDL `SCHOLARSHIPS` trên SQL Server (SSMS 20)

Mở [database/scholarships_ssms.sql](database/scholarships_ssms.sql) trong **SSMS 20** và nhấn `F5` để tạo tự động CSDL **`SCHOLARSHIPS`**, 5 bảng chuẩn hóa (`Universities`, `Scholarships`, `ScholarshipUniversities`, `ScholarshipValueTiers`, `ScholarshipEligibility` có comment giải thích từng thuộc tính bằng tiếng Việt), nạp trọn **14 trường ĐH + 22 bản ghi mẫu Verified** và xuất nhanh **Database Diagram (ERD)** phục vụ đối chiếu với Team Engineer (`Tiến Trình`).

---

## 3. Quy trình Phối hợp Đối xứng 1–1 (`Gia Khánh ⇄ Ngọc Sĩ`)

1. **Chia đôi nguồn khảo sát 50/50** theo phân công trong [docs/PLAN_TEAM_DATA.md](docs/PLAN_TEAM_DATA.md):
   - **Lô A (Gia Khánh thu thập • Ngọc Sĩ duyệt chéo — 11 bản ghi):** Khối Kỹ thuật (`HUST, DUT, HCMUT`) + 2 Trường Tư thục (`ĐH FPT, VinUni`) + 5 Quỹ độc lập (`VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường`) + Du học (`MEXT Nhật Bản`).
   - **Lô B (Ngọc Sĩ thu thập • Gia Khánh duyệt chéo — 11 bản ghi):** Khối Kinh tế (`NEU, HCE, UEH`) + Khối Sư phạm (`HNUE, DHS, HCMUE`) + Khối Y Dược (`HMU, Hue-UMP, UMP`) + 2 Quỹ độc lập (`Nâng bước thủ khoa, Lawrence S. Ting`).
2. **Ghi chép nguồn chính thống** theo [data/raw_notes/school_research_template.md](data/raw_notes/school_research_template.md) và tổng hợp vào [docs/SPRINT1_RESEARCH_REPORT.md](docs/SPRINT1_RESEARCH_REPORT.md).
3. **Chuẩn hóa dữ liệu mẫu** vào [data/samples/scholarships_sample_v1.json](data/samples/scholarships_sample_v1.json) khớp từ điển [docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md).
4. **Kiểm chứng chéo 2 cổng** theo [docs/VERIFICATION_CHECKLIST.md](docs/VERIFICATION_CHECKLIST.md): Chạy `python scripts/validate_samples.py` (`0 lỗi`), sau đó **Gia Khánh duyệt Lô B của Ngọc Sĩ** và **Ngọc Sĩ duyệt Lô A của Gia Khánh** trước khi chốt `"verified"`.
