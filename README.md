# HocGi.vn — Module Dữ liệu Học bổng (Team Data)

Kho lưu trữ kết quả Research, Thiết kế Cấu trúc Dữ liệu (Schema), Bộ Dữ liệu Mẫu và Công cụ Kiểm chứng của **Team Data (`[TVTS.27] DEV`)** cho dự án Học bổng trên [**hocgi.vn**](https://hocgi.vn/).

- **Team Data Lead:** Gia Khánh
- **Phối hợp Ban Dev:** Team Engineer (Lead: Trình) & Team UX / User Experiment (Lead: Khánh Ly)
- **Website sản phẩm:** [hocgi.vn](https://hocgi.vn/)
- **Checklist tiến độ chung (PM):** [Google Sheets Ban Dev](https://docs.google.com/spreadsheets/d/1CHCwGqnVPTX3k5uJVppNGqKeQx67Rg_U07v7DMU6P1c/edit)
- **Slide báo cáo Sprint 1 (03/01):** [Bản PDF (`docs/Slide_HocGi_TVTSQT_Sprint1.pdf`)](docs/Slide_HocGi_TVTSQT_Sprint1.pdf)

---

## 1. Cấu trúc Thư mục

```text
HocGi-TVTSQT/
├── README.md                                 # Hướng dẫn nhanh & quy trình làm việc của Team Data
├── docs/
│   ├── PLAN_TEAM_DATA.md                     # Kế hoạch toàn trình Sprint 1 -> Sprint 4 & đối chiếu yêu cầu PM
│   ├── SPRINT1_RESEARCH_REPORT.md            # [Đầu ra Sprint 1] Báo cáo khảo sát 14 trường ĐH + 7 Quỹ độc lập + Du học
│   ├── DATA_DICTIONARY.md                    # [Đầu ra Sprint 1] Đặc tả Schema v1.0, ERD & Indexing cho Team Engineer
│   ├── VERIFICATION_CHECKLIST.md             # [Đầu ra Sprint 1] Checklist kiểm chứng thông tin 5 bước (4 mắt)
│   ├── Slide_HocGi_TVTSQT_Sprint1.pdf        # Bản PDF bộ slide báo cáo Sprint 1 (xuất từ Canva)
│   └── assets/                               # 12 ảnh trường ĐH thực tế (Hà Nội, Huế/Đà Nẵng, TP.HCM)
├── schemas/
│   └── scholarship_schema_v1.json            # JSON Schema chuẩn hóa cấu trúc học bổng (v1.0)
├── data/
│   ├── raw_notes/
│   │   └── school_research_template.md       # Phiếu ghi chép khảo sát dùng chung cho Trường ĐH & Quỹ độc lập
│   └── samples/
│       ├── scholarships_sample_v1.json       # [Đầu ra Sprint 1] 22 bản ghi mẫu chính thống (14 ĐH + 7 Quỹ + 1 Du học)
│       └── scholarships_sample_v1.csv        # Bảng phẳng UTF-8 tự động sinh ra để mở Excel / Google Sheets
└── scripts/
    └── validate_samples.py                   # Script Python chuẩn kiểm tra hợp lệ dữ liệu, thống kê & xuất CSV
```

---

## 2. Chạy Kiểm tra Dữ liệu Mẫu (Không cần cài thư viện ngoài)

Chỉ cần **Python 3.9+**, chạy tại thư mục gốc dự án:

```powershell
python scripts/validate_samples.py
```

Script tự động kiểm tra toàn bộ **22 bản ghi mẫu** theo `schemas/scholarship_schema_v1.json`, in bảng thống kê độ phủ theo Khu vực / Khối ngành / Phạm vi / Đối tượng và đồng bộ ra `data/samples/scholarships_sample_v1.csv`.

---

## 3. Quy trình 4 Bước cho Thành viên Team Data trong Sprint 1 (Tới CN 03/01)

1. **Nhận cụm khảo sát** theo phân công trong [docs/PLAN_TEAM_DATA.md](docs/PLAN_TEAM_DATA.md) (Kỹ thuật+FPT / Kinh tế+VinUni / Sư phạm 3 miền / Y Dược 3 miền & nhóm Quỹ tổ chức độc lập).
2. **Ghi chép nguồn chính thống** (Trường ĐH hoặc Quỹ độc lập như *VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting*) theo mẫu [data/raw_notes/school_research_template.md](data/raw_notes/school_research_template.md) và cập nhật vào [docs/SPRINT1_RESEARCH_REPORT.md](docs/SPRINT1_RESEARCH_REPORT.md).
3. **Hoàn thiện bản ghi mẫu** trong [data/samples/scholarships_sample_v1.json](data/samples/scholarships_sample_v1.json) khớp từ điển [docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md).
4. **Kiểm duyệt chéo 4 mắt** theo [docs/VERIFICATION_CHECKLIST.md](docs/VERIFICATION_CHECKLIST.md) và chạy `python scripts/validate_samples.py` đạt `0 lỗi` trước khi chuyển `review_status` sang `"verified"`.
