# KỊCH BẢN THUYẾT TRÌNH BÁO CÁO SPRINT 1 — TEAM DATA

- **Người trình bày:** **Gia Khánh** (Lead Team Data) & **Ngọc Sĩ** (Thành viên)
- **Người nghe:** Anh PM, **Tiến Trình** (Lead Team Engineer), **Khánh Ly** (Lead Team UX) và các bạn trong Ban Dev `[TVTS.27]`
- **Thời gian báo cáo:** Chủ Nhật, `03/01/2027` — **Thời lượng dự kiến:** `12 – 15 phút` *(trình bày chậm rãi, rõ ràng, giải thích kỹ từng phần để cả người không chuyên về dữ liệu cũng hiểu ngay)*
- **Tài liệu mở song song khi trình bày:**
  - Bộ slide 15 trang: `docs/SLIDE_SPRINT1.pdf`
  - Bản chạy thử CSDL trên SSMS 20: `database/scholarships_ssms.sql`

> [!TIP]
> **Mẹo nói để thật tự nhiên và dễ nghe:** Bạn không cần học thuộc từng chữ. Hãy bám theo mạch **4 câu hỏi lớn**: *(1) Ngoài thực tế học bổng có những dạng nào? → (2) Vậy mình tổ chức dữ liệu và thiết kế 9 bảng CSDL như thế nào để lưu cho đủ và gợi ý cho đúng? → (3) Làm sao 2 người kiểm soát được dữ liệu sạch không bị sai số liệu? → (4) Tuần tới làm tiếp ra sao và cần chốt gì với Team Engineer & Team UX?*

---

## PHẦN 1: KHẢO SÁT NGUỒN HỌC BỔNG THỰC TẾ (SLIDE 1 – 4 | ~3 PHÚT)

### Slide 1 — Trang bìa *(25 giây)*
- **Ý chính cần truyền đạt:** Chào hỏi ngắn gọn, giới thiệu 2 thành viên Team Data và báo trước 4 phần sẽ trình bày.
- **Lời nói gợi ý:**
  > "Em chào anh PM và mọi người trong Ban Dev ạ. Em là Gia Khánh, cùng với Ngọc Sĩ phụ trách **Team Data** cho tính năng Học bổng trên **hocgi.vn**.
  > Hôm nay bọn em xin trình bày kết quả Sprint 1 theo 4 phần chính:
  > Thứ nhất là bức tranh khảo sát thực tế nguồn học bổng ở 3 miền và các quỹ độc lập.
  > Thứ hai là cách bọn em thiết kế **cấu trúc dữ liệu 45 trường** và dựng chạy thử **cơ sở dữ liệu 9 bảng trên SSMS 20**.
  > Thứ ba là bộ **22 bản ghi mẫu chính thống** kèm **checklist kiểm chứng thông tin 2 cổng** để đảm bảo dữ liệu không bị sai lệch.
  > Và cuối cùng là kế hoạch Sprint 2–3–4 cùng những điểm cần chốt nhanh với Tiến Trình và Khánh Ly hôm nay."

### Slide 2 — Phạm vi Khảo sát: 14 Trường Đại học Tiêu biểu *(45 giây)*
- **Ý chính cần truyền đạt:** Giải thích cách chọn mẫu có chủ đích để cấu trúc dữ liệu không bỏ sót tình huống thực tế.
- **Lời nói gợi ý:**
  > "Để bộ dữ liệu và cơ sở dữ liệu sau này không bị thiếu sót khi mở rộng toàn quốc, thay vì chọn ngẫu nhiên 5 trường, bọn em chọn đại diện **14 trường Đại học**:
  > Gồm **12 trường công lập** chia đều 3 khu vực **Hà Nội, Huế – Đà Nẵng và TP.HCM** — ở mỗi khu vực đều chọn đủ 4 khối ngành là **Kỹ thuật, Kinh tế, Sư phạm và Y Dược** — cộng thêm **2 trường tư thục tiêu biểu là VinUni và Đại học FPT**.
  > Đặc biệt cụm **Huế – Đà Nẵng** gồm Bách khoa Đà Nẵng, Kinh tế Huế, Sư phạm Huế và Y Dược Huế được bọn em khảo sát rất kỹ vì đây là khu vực học sinh Quảng Trị đăng ký đông nhất."

### Slide 3 — Thực tế Học bổng tại 3 Khu vực Trọng điểm *(55 giây)*
- **Ý chính cần truyền đạt:** Cho mọi người thấy chính sách học bổng mỗi trường rất khác nhau.
- **Lời nói gợi ý:**
  > "Khi đọc trực tiếp đề án tuyển sinh và trang Phòng Công tác Sinh viên của 14 trường này thì thấy học bổng thực tế cực kỳ đa dạng:
  > - Ở **Hà Nội**, Bách khoa Hà Nội (HUST) có quỹ Trần Đại Nghĩa hỗ trợ 50–100% học phí cho sinh viên khó khăn; Kinh tế Quốc dân (NEU) xét khuyến khích học tập rất chặt theo số tín chỉ và điểm thi lần đầu; còn VinUni có gói tài năng 50–100% toàn khóa.
  > - Ở **Huế – Đà Nẵng**, Bách khoa Đà Nẵng (DUT) thưởng tiền mặt 10–40 triệu cho tân sinh viên giỏi; Kinh tế Huế (HCE) miễn 50–100% học phí kỳ 1 nhưng **chỉ tính điểm thi THPT thuần, không cộng điểm ưu tiên**.
  > - Ở **TP.HCM**, UEH chia 3 bậc học bổng từ 50 đến 150% học phí kỳ đầu; ĐH FPT có học bổng Nguyễn Văn Đạo giảm 10–100% toàn khóa 4 năm.
  > - Riêng khối **Sư phạm** ở cả 3 miền đều có chính sách **Nghị định 116** hỗ trợ 100% học phí và 3,63 triệu tiền sinh hoạt mỗi tháng, nhưng đi kèm điều kiện ràng buộc rất quan trọng ở slide tiếp theo."

### Slide 4 — Học bổng Ngoài trường & 4 Khác biệt Cốt lõi *(1 phút)*
- **Ý chính cần truyền đạt:** Giới thiệu 7 quỹ ngoài trường + MEXT và phân tích đủ **4 khác biệt** dẫn thẳng sang thiết kế CSDL.
- **Lời nói gợi ý:**
  > "Ngoài học bổng của từng trường, bọn em khảo sát thêm **7 quỹ học bổng độc lập rất lớn** gồm *VietSeeds, VietHope, Odon Vallet, Lương Văn Can, Tiếp sức đến trường, Nâng bước thủ khoa, Lawrence S. Ting*, và 1 học bổng du học làm mẫu đối chứng là **MEXT Nhật Bản**. Lý do là nhiều học sinh Quảng Trị có hoàn cảnh khó khăn hoặc học rất giỏi nhưng lại không biết đến các quỹ này, trong khi các quỹ mở cho sinh viên nhiều trường cùng nộp.
  > Từ toàn bộ khảo sát đó, bọn em tổng hợp ra **4 khác biệt cốt lõi** bắt buộc phải xử lý khi thiết kế dữ liệu:
  > 1. **Về giá trị:** Có nơi cho tiền mặt VNĐ, có quỹ tính bằng ngoại tệ USD hay Yên Nhật kèm chương trình cố vấn (Mentoring), có trường lại miễn giảm theo % học phí chia nhiều bậc khác nhau.
  > 2. **Về kỳ hạn:** Cùng ghi là '100% học phí', nhưng Kinh tế Huế hay UEH chỉ miễn **1 học kỳ đầu**, còn FPT, VinUni hay Sư phạm là miễn **toàn khóa 4 đến 6 năm** — nếu không tách rõ thời hạn thì học sinh rất dễ hiểu nhầm.
  > 3. **Về ràng buộc:** Cần tách rõ 3 tầng — điều kiện đầu vào để nhận, điều kiện giữ GPA mỗi năm để không bị cắt, và đặc biệt là **cam kết phục vụ trong ngành giáo dục hoặc phải bồi hoàn tiền theo Nghị định 116**.
  > 4. **Về cách nộp đơn:** Nhiều trường công lập xét tự động khi nhập học, nhưng FPT, VinUni, các quỹ độc lập và MEXT đòi học sinh lớp 12 phải chủ động viết bài luận, phỏng vấn sớm và còn chia thành nhiều đợt nộp khác nhau."

---

## PHẦN 2: CẤU TRÚC DỮ LIỆU & THIẾT KẾ CSDL 9 BẢNG (SLIDE 5 – 7 | ~4 PHÚT 30 GIÂY)

### Slide 5 — Cấu trúc Dữ liệu Chuẩn hóa (45 Trường / 5 Nhóm) *(1 phút 30 giây)*
- **Ý chính cần truyền đạt:** Giải thích dễ hiểu **tại sao lại có 45 trường thông tin**, mỗi nhóm lưu cái gì, và ví dụ JSON bên phải dùng để làm gì.
- **Lời nói gợi ý:**
  > "Từ 4 khác biệt thực tế vừa rồi, bọn em xây dựng **bộ cấu trúc dữ liệu chuẩn hóa gồm 45 trường thông tin**, chia rất gọn thành **5 nhóm** để cả bộ lọc lẫn trang chi tiết đều dùng được:
  > - **Nhóm 1 — Thông tin chung (10 trường):** Lưu mã số định danh `Id`, tên học bổng, mùa tuyển sinh (ví dụ `2025-2026`), tên đơn vị cấp, phạm vi áp dụng theo trường (chỉ áp dụng trường cụ thể, áp dụng toàn quốc cho 7 quỹ, hay du học nước ngoài), khu vực và quốc gia.
  > - **Nhóm 2 — Đối tượng & Ngành học (7 trường):** Lưu rõ học bổng này dành cho ai (`Học sinh lớp 12`, `Tân sinh viên`, hay `Sinh viên đại học`), phạm vi ngành (áp dụng mọi ngành hay chỉ nhóm ngành hẹp như Sư phạm, Y đặc thù), khối ngành và các thẻ đặc trưng như *thủ khoa*, *hoàn cảnh khó khăn*, *học sinh Quảng Trị*.
  > - **Nhóm 3 — Giá trị & Quyền lợi (10 trường):** Lưu cả đơn vị tiền gốc (VNĐ/USD/JPY), mức quy đổi VNĐ tối thiểu – tối đa để web sắp xếp được từ cao xuống thấp, phần trăm miễn học phí, thời hạn (1 kỳ hay toàn khóa), các quyền lợi đi kèm như *ký túc xá, vé máy bay, Mentoring*, và danh sách nhiều bậc thưởng.
  > - **Nhóm 4 — Điều kiện & Cách nộp đơn (12 trường):** Lưu đủ 3 tầng điều kiện (đầu vào, duy trì GPA, cam kết NĐ 116), hồ sơ cần chuẩn bị, hình thức nộp (xét tự động hay nộp online/phỏng vấn), ngày mở – hạn chót, danh sách nhiều đợt nộp, kèm **hướng dẫn nộp từng bước (Bước 1 → Bước 2 → Bước 3)** và **link form nộp riêng** nếu khác với link bài thông báo.
  > - **Nhóm 5 — Hiển thị & Xác minh nguồn (6 trường):** Lưu trạng thái (đang mở đơn hay tham khảo theo năm), mô tả ngắn trên thẻ danh sách, **mô tả chi tiết** cho những quỹ phức tạp, từ khóa tìm kiếm, đường dẫn thông báo gốc và cờ xác minh `Verification`.
  >
  > Nhìn sang ô màu đen bên phải là **ví dụ thực tế định dạng JSON** mà Team Data bàn giao cho Team Engineer: một học bổng có thể có nhiều bậc thưởng nằm gọn trong `value_tiers` (Toàn phần 100%, Bán phần 50%), và các tiêu chí điểm thi THPT, cờ không cộng điểm ưu tiên, GPA, IELTS nằm gọn trong `eligibility_criteria`. Cách tổ chức này giúp web lọc cực chính xác mà không làm dữ liệu bị rối."

### Slide 6 — Lược đồ Cơ sở Dữ liệu `SCHOLARSHIPS` trên SSMS 20 (9 Bảng) *(2 phút)*
- **Ý chính cần truyền đạt:** Giải thích thật kỹ và dễ hiểu **từng bảng trong 9 bảng** và **từng mối quan hệ** trên hình `db_diagram` chạy thật.
- **Thao tác gợi ý:** Chỉ trực tiếp vào sơ đồ 9 bảng bên trái slide (nếu anh PM hoặc Tiến Trình muốn kiểm chứng, bạn mở ngay SSMS 20 chạy 1 trong 4 truy vấn demo).
- **Lời nói gợi ý:**
  > "Từ 45 trường thông tin đó, bọn em đã chuyển thành thiết kế **cơ sở dữ liệu quan hệ 9 bảng** và chạy thử thực tế trên **SQL Server Management Studio 20** (tên CSDL là `SCHOLARSHIPS`), nạp đủ 14 trường, 13 ngành và 22 học bổng mẫu để tạo ra đúng bức ảnh lược đồ bên trái.
  > Để mọi người dễ theo dõi, em chia 9 bảng này thành **3 nhóm rất rõ ràng**:
  >
  > - **Nhóm 1 — 2 bảng danh mục nền tảng (ở góc trên trái và trên phải):**
  >   1. `Universities`: lưu danh sách trường đại học (gồm khóa chính `Id`, mã trường Bộ GD&ĐT như `BKA`, `DDK`, tên trường, khu vực, công lập/tư thục).
  >   2. `Majors`: lưu danh sách ngành học (khóa chính `Id`, mã ngành, tên ngành, khối ngành). Việc tách 2 bảng này theo khóa `Id` giúp ghép trực tiếp vào danh mục trường và ngành hiện có trên `hocgi.vn`.
  >
  > - **Nhóm 2 — Bảng trung tâm và 2 bảng nối Nhiều–Nhiều (ở giữa):**
  >   3. `Scholarships`: là **bảng trung tâm** chứa thông tin chính của học bổng — từ tên, mùa học, đơn vị cấp, phạm vi trường/ngành, giá trị, cách nộp, hạn nộp, link gốc, trạng thái xác minh `Verification`, cho đến 3 cột tùy chọn cho trang chi tiết (`DetailedDescription`, `ApplicationSteps`, `ApplyUrl` — cho phép để trống với học bổng xét tự động).
  >   4. `ScholarshipUniversities`: là **bảng nối nhiều–nhiều (N–N)** giữa học bổng và trường đại học. Một trường có nhiều học bổng, và ngược lại một quỹ học bổng cũng có thể áp dụng cho nhiều trường.
  >   5. `ScholarshipMajors`: là **bảng nối nhiều–nhiều (N–N)** giữa học bổng và ngành học — cực kỳ cần thiết cho các học bổng giới hạn ngành như Sư phạm Nghị định 116 hay chuyên ngành Y đặc thù.
  >
  > - **Nhóm 3 — 4 bảng mở rộng cho tính năng Gợi ý và Vận hành thực tế:**
  >   6. `ScholarshipValueTiers` (**quan hệ 1–nhiều** với `Scholarships`): lưu nhiều bậc thưởng trong cùng một chương trình như 50% / 70% / 100% / 150%, sắp xếp theo thứ tự từ cao xuống thấp.
  >   7. `ScholarshipEligibility` (**quan hệ 1–1** với `Scholarships`): tách riêng các cột điều kiện lọc (điểm thi THPT, cờ không cộng điểm ưu tiên, học bạ, GPA, IELTS, hoàn cảnh khó khăn, tỉnh thành, đối tượng) để thuật toán gợi ý truy vấn gọn nhẹ.
  >   8. `ScholarshipRounds` (**quan hệ 1–nhiều**, tùy chọn): chỉ phát sinh dòng khi học bổng có **từ 2 đợt nộp trở lên trong cùng một năm**, ví dụ VinUni có đợt Xét tuyển Sớm và đợt Chính thức, hay ĐH FPT có đợt xét hồ sơ và đợt thi học bổng.
  >   9. `ScholarshipReports` (**quan hệ 1–nhiều**): lưu báo cáo phản hồi của người dùng trên web khi phát hiện link hỏng, hết hạn hoặc sai số liệu, giúp Team Data sửa kịp thời.
  >
  > Toàn bộ các khóa ngoại từ bảng con về `Scholarships` đều cài xóa dây chuyền (`ON DELETE CASCADE`), còn danh mục `Universities` và `Majors` được bảo vệ không cho xóa nhầm khi đang gắn học bổng."

### Slide 7 — Quan hệ Linh hoạt, Tối ưu Tốc độ Lọc & Bản mẫu SQL *(1 phút)*
- **Ý chính cần truyền đạt:** Tóm tắt 3 điểm kỹ thuật chính để trao đổi sâu với Tiến Trình.
- **Lời nói gợi ý:**
  > "Slide 7 tóm gọn 3 điểm kỹ thuật bọn em đề xuất cùng Tiến Trình:
  > - **Thứ nhất, cách xử lý phạm vi linh hoạt:** Khi kết hợp bảng nối N–N với 2 cột cờ phạm vi (`UniversityScope` và `MajorScope`), ta xử lý gọn cả 4 tình huống thực tế: học bổng riêng 1 trường ngành hẹp (gắn dòng vào cả 2 bảng nối), học bổng mở mọi ngành của 1 trường (bảng ngành để trống), 7 quỹ độc lập toàn quốc (bảng trường để trống, đánh dấu `all_domestic`), và du học MEXT (`study_abroad`).
  > - **Thứ hai, tối ưu tốc độ lọc bằng Index:** Đề xuất đánh chỉ mục cho 4 nhóm cột người dùng bấm lọc nhiều nhất là *khu vực & trạng thái*, *phạm vi trường/ngành*, *khoảng giá trị VNĐ* và *hạn nộp*.
  > - **Thứ ba, bản mẫu SQL chạy thực tế:** Toàn bộ file `scholarships_ssms.sql` đều có chú thích tiếng Việt từng cột, nạp sẵn dữ liệu thật và có sẵn **4 câu truy vấn kiểm thử** — từ lọc theo trường/ngành, xem các đợt nộp, kiểm tra cảnh báo Nghị định 116 cho đến tự động lấy `ApplyUrl` hoặc quay về `SourceUrl` khi không có link nộp riêng."

---

## PHẦN 3: BỘ 22 BẢN GHI MẪU & CHECKLIST KIỂM CHỨNG 2 CỔNG (SLIDE 8 – 11 | ~3 PHÚT)

### Slide 8 — Tổng quan Bộ 22 Học bổng Mẫu Chính thống *(45 giây)*
- **Ý chính cần truyền đạt:** Cho thấy độ phủ cân đối và thực chất của bộ mẫu bàn giao.
- **Lời nói gợi ý:**
  > "Về bộ dữ liệu mẫu bàn giao cho Team Engineer, bọn em đã hoàn thiện **22 bản ghi chính thống** gồm **14 trường Đại học** (12 công lập, 2 tư thục), **7 quỹ độc lập** và **1 học bổng du học Nhật Bản MEXT**. Cả 22 bản ghi đều đã qua kiểm chứng và đạt **0 lỗi**.
  > Nhìn vào phân bổ bên dưới: dữ liệu phủ đều cả 3 miền và toàn quốc; phủ đủ 4 khối ngành và nhóm đa ngành; bao quát đồng thời cả **học sinh lớp 12 (14 mẫu)**, **tân sinh viên (19 mẫu)** và **sinh viên đại học (13 mẫu)**. Trong đó có **17 mẫu** ghi rõ điều kiện duy trì hàng năm, **3 mẫu** có cảnh báo cam kết Nghị định 116, **13 mẫu tự nộp đơn** đã viết sẵn mô tả chi tiết & hướng dẫn nộp từng bước, và **2 mẫu** có nhiều đợt nộp."

### Slide 9 — Danh mục Chi tiết 22 Học bổng Mẫu (JSON & CSV) *(35 giây)*
- **Ý chính cần truyền đạt:** Điểm danh nhanh 22 nguồn thật đã xuất đủ 2 định dạng tiện dùng cho cả Engineer lẫn UX.
- **Lời nói gợi ý:**
  > "Đây là danh sách cụ thể cả 22 học bổng mẫu bọn em đã chuẩn hóa. Toàn bộ được xuất đồng thời ở 2 định dạng: file **JSON** để Team Engineer nạp thẳng vào CSDL hoặc API, và file **CSV chuẩn tiếng Việt UTF-8** để Team UX và các anh chị tư vấn viên mở trực tiếp trên Excel hay Google Sheets đọc rất nhanh."

### Slide 10 — Quy trình Kiểm chứng Thông tin 2 Cổng *(1 phút)*
- **Ý chính cần truyền đạt:** Giải thích kỹ quy trình kiểm kê dữ liệu phù hợp với team chỉ có 2 người — vừa nhanh, vừa chặt.
- **Lời nói gợi ý:**
  > "Thông tin học bổng ảnh hưởng trực tiếp tới quyết định chọn trường và tài chính của học sinh lớp 12, nên sai số liệu là điều tối kỵ. Với team 2 người, bọn em thiết kế **quy trình kiểm chứng 2 cổng** kết hợp máy và người:
  > - **Bước nền — Chỉ lấy nguồn Cấp 1 đến Cấp 3:** Ưu tiên cao nhất là văn bản pháp quy, file PDF Đề án tuyển sinh, trang chủ quỹ (Cấp 1); tiếp theo là trang Phòng CTSV và báo chính thống đồng tổ chức (Cấp 2); hoặc Fanpage có xác thực của trường khi web chưa kịp đăng (Cấp 3). **Cấm tuyệt đối nguồn Cấp 4** là các blog tổng hợp trôi nổi không dẫn link gốc.
  > - **Cổng 1 — Kiểm lỗi tự động bằng máy (`validate_samples.py`):** Trước khi gửi duyệt, người nhập chạy script Python trong 1 giây để máy tự kiểm tra 100% lỗi kỹ thuật trên đủ 45 trường: đúng danh mục chuẩn, không trùng mã `Id`, không có chuyện mức tiền tối thiểu lớn hơn mức tối đa, định dạng ngày tháng và link hợp lệ, và kiểm độ dài chữ không bị tràn khi mở trên điện thoại.
  > - **Cổng 2 — Kiểm duyệt chéo 4 mắt:** Nguyên tắc bắt buộc là **không ai tự duyệt bài của mình**. Lô của Gia Khánh thì Ngọc Sĩ mở link gốc duyệt lại, lô của Ngọc Sĩ thì Gia Khánh duyệt lại; nhật ký ai nhập – ai duyệt được lưu trên Google Sheets nội bộ, đạt 100% mới gắn `Verification = verified` lên web."

### Slide 11 — Bộ Tiêu chí Kiểm duyệt S-V-C-A & Chặn Lỗi Nghiêm trọng *(45 giây)*
- **Ý chính cần truyền đạt:** Giải thích rõ 4 chữ S–V–C–A khi duyệt chéo ở Cổng 2 và cơ chế chặn lỗi nghiêm trọng.
- **Lời nói gợi ý:**
  > "Để người duyệt chéo không mất nhiều thời gian nhưng không bỏ sót điểm nhạy cảm, bọn em gói gọn thành **4 nhóm tiêu chí S-V-C-A** (kiểm tra dưới 90 giây mỗi bản ghi):
  > - **S — Nguồn gốc:** Bấm mở trực tiếp link gốc xem còn sống không, đúng mùa tuyển sinh không, và nếu là học bổng thường niên chưa mở đợt 2027 thì phải gắn nhãn *tham khảo theo năm*, không được để nhầm là đang mở đơn.
  > - **V — Giá trị:** Đúng tiền tệ gốc và đặc biệt kiểm kỹ thời hạn — tuyệt đối không nhầm học bổng 1 học kỳ thành toàn khóa.
  > - **C — Điều kiện:** Kiểm xem trường có trừ điểm ưu tiên không, có giới hạn ngành hẹp không, và có ghi đủ cảnh báo bồi hoàn Nghị định 116 không.
  > - **A — Nộp hồ sơ:** Phân biệt đúng xét tự động hay phỏng vấn riêng, đủ giấy tờ đặc thù như *tâm thư viết tay* và hướng dẫn từng bước.
  > Bất kỳ bản ghi nào mắc **lỗi nghiêm trọng** như dùng nguồn Cấp 4, sai số tiền, nhầm kỳ hạn hay sót cảnh báo Nghị định 116 sẽ bị chặn lại ngay, không được phép đưa lên web."

---

## PHẦN 4: LỘ TRÌNH SPRINT 2–3–4, PHỐI HỢP LIÊN TEAM & PHÂN CÔNG (SLIDE 12 – 15 | ~3 PHÚT)

### Slide 12 — Lộ trình Triển khai Sprint 2 – 3 – 4 & Cách Gợi ý *(1 phút 10 giây)*
- **Ý chính cần truyền đạt:** Giải thích rõ kế hoạch vừa sức 2 người bám sát các mốc Ban Dev (`09/01`, `14/01`, `18/01`, `23/01`, `27/01`) và cơ chế gợi ý 2 bước dễ hiểu.
- **Lời nói gợi ý:**
  > "Bám sát lịch chung của Ban Dev tới ngày ra mắt `27/01`, bọn em chia lộ trình vừa sức cho 2 thành viên như sau:
  > - **Sprint 2 (`04–10/01`):** Khớp mã trường và mã ngành thật trên `hocgi.vn`, lập bảng Google Sheets nhập liệu khóa sẵn danh mục chuẩn, và thu thập **45–60 học bổng lõi** phủ sâu 14 trường trọng điểm, 7 quỹ độc lập và Quỹ khuyến học Quảng Trị — kịp nạp dữ liệu thật lên bản thử nghiệm ngày `09/01`.
  > - **Sprint 3 (`11–17/01`):** Mở rộng có chọn lọc lên **75–95 học bổng** (bổ sung thêm 6–8 trường học sinh Quảng Trị hay thi và 5–6 học bổng du học tiêu biểu), duyệt chéo 2 người và chạy kiểm thử trên **10 hồ sơ học sinh giả lập** để chốt bản thử ngày `14/01`.
  > - **Về Cách Gợi ý học bổng phù hợp (thang 100 điểm):** Bọn em đề xuất cơ chế 2 bước rất rõ ràng: **Bước 1** lọc bỏ ngay những học bổng sai bậc học, sai khu vực hoặc đã đóng đơn; **Bước 2** chấm điểm ưu tiên theo 5 yếu tố là *trường/khu vực (25đ)*, *điểm thi/GPA/HSG (25đ)*, *khối ngành (20đ)*, *ngoại ngữ (15đ)* và *hoàn cảnh khó khăn / quê Quảng Trị (15đ)*. Nếu hồ sơ nào lọc ra ít hơn 3 kết quả thì hệ thống tự gợi ý thêm **7 quỹ độc lập toàn quốc** để học sinh không bao giờ gặp trang trắng.
  > - **Sprint 4 (`18–27/01`):** Tham gia đủ 2 đợt kiểm thử (`18/01` nội bộ Ban và `23/01` cùng các anh chị tư vấn viên TVTS), rà lại 100% link còn sống trước khi ra mắt chính thức ngày `27/01`, và duy trì lịch cập nhật định kỳ 2 đợt mỗi năm (Tháng 4–5 và Tháng 8–9). Nếu vướng lịch thi, team cam kết giữ cứng ngưỡng sàn **60–70 học bổng lõi sạch 0 lỗi**."

### Slide 13 — Phối hợp Team Engineer & Team UX *(45 giây)*
- **Ý chính cần truyền đạt:** Chốt rõ những đầu việc cần thống nhất ngay sau buổi họp hôm nay với Tiến Trình và Khánh Ly.
- **Lời nói gợi ý:**
  > "Để tuần sau cả 3 team chạy khớp nhịp với nhau, sau buổi họp hôm nay bọn em rất mong chốt nhanh 2 nhóm việc:
  > - Với **Team Engineer (Tiến Trình):** Nhờ Trình góp ý lược đồ 9 bảng trong file `scholarships_ssms.sql`, gửi giúp bọn em danh sách `Universities` và `Majors` hiện có trên `hocgi.vn`, và chốt định dạng file nhập dữ liệu lên bản thử nghiệm.
  > - Với **Team UX (Khánh Ly):** Rất mong khớp với Ly bộ lọc 5 nhóm, form hỏi gợi ý ngắn gọn tối đa 5 câu để học sinh bấm chưa tới 30 giây trên điện thoại, cũng như cách trình bày bảng nhiều bậc thưởng, hướng dẫn nộp từng bước và hộp cảnh báo Nghị định 116."

### Slide 14 — Phân công Công việc Team Data — Sprint 1 *(40 giây)*
- **Ý chính cần truyền đạt:** Minh bạch khối lượng công việc chia đều 50/50 và kiểm duyệt chéo của 2 thành viên.
- **Lời nói gợi ý:**
  > "Đây là bảng phân công thực tế của Team Data trong Sprint 1.
  > Em phụ trách khảo sát & chuẩn hóa **Lô A gồm 11 học bổng** (khối Kỹ thuật, 2 trường Tư thục, 5 Quỹ độc lập và du học MEXT), cùng phần thiết kế cấu trúc 45 trường, lược đồ 9 bảng trên SSMS 20 và script kiểm lỗi tự động.
  > **Ngọc Sĩ** phụ trách **Lô B gồm 11 học bổng** (khối Kinh tế, Sư phạm, Y Dược và 2 Quỹ còn lại), rà soát toàn bộ danh mục chuẩn và hoàn thiện bộ checklist kiểm chứng 2 cổng S-V-C-A.
  > Sau đó hai anh em đổi lô kiểm duyệt chéo toàn bộ 22/22 mẫu cho nhau để hoàn thành trọn vẹn Sprint 1."

### Slide 15 — Cảm ơn, Link Tài liệu & Q&A *(25 giây)*
- **Lời nói kết thúc:**
  > "Trên màn hình là đường dẫn trực tiếp tới website **hocgi.vn**, kho **GitHub Repo** chứa toàn bộ dữ liệu mẫu, tài liệu đặc tả, file SQL SSMS 20 và bảng **Google Sheets tiến độ Ban Dev**.
  > Cảm ơn anh PM, Tiến Trình, Khánh Ly và mọi người đã lắng nghe — bọn em rất mong nhận góp ý để chốt hướng làm chung cho Sprint 2 ạ!"

---

## PHỤ LỤC: CÂU HỎI Q&A DỰ KIẾN & CÁCH TRẢ LỜI GỌN, THUYẾT PHỤC

1. **PM hỏi: *"Team chỉ có 2 người, mục tiêu 75–95 học bổng tới 17/01 có bị quá tải không?"***
   - *Trả lời:* "Dạ bọn em đã đo theo tốc độ thực tế của Sprint 1: hiện đã có sẵn 22 mẫu, nên trong 2 tuần tới mỗi bạn chỉ cần làm khoảng 15–18 mẫu mỗi tuần (tức 2–3 học bổng mỗi ngày), kết hợp bảng Google Sheets khóa sẵn danh mục và AI hỗ trợ tóm tắt PDF nên hoàn toàn làm kịp. Ngoài ra bọn em cũng đặt sẵn ngưỡng an toàn là **60–70 học bổng lõi sạch 0 lỗi** để chắc chắn không trễ ngày ra mắt `27/01`."

2. **Tiến Trình (Engineer) hỏi: *"Web `hocgi.vn` dùng PostgreSQL/MySQL/MongoDB chứ không dùng SQL Server thì file SSMS 20 dùng thế nào?"***
   - *Trả lời:* "File `scholarships_ssms.sql` là bản chạy thử 9 bảng để mọi người nhìn trực quan các mối quan hệ và test dữ liệu thật, đồng thời bọn em đã tách sẵn `Universities` và `Majors` dùng khóa `Id` để ghép thẳng vào DB hiện tại của `hocgi.vn`. Dữ liệu bàn giao chính vẫn là file JSON (`scholarships_sample_v1.json`) và tài liệu `DATA_DICTIONARY.md` — nếu Trình dùng PostgreSQL thì có thể giữ tách 9 bảng hoặc gộp 2 bảng bậc thưởng và điều kiện thành cột JSON đều rất gọn. Hôm nay Trình chốt hệ quản trị nào thì đầu tuần bọn em xuất đúng định dạng cho Trình."

3. **Khánh Ly (UX) hỏi: *"Đầu tháng 1 nhiều trường chưa ra thông báo học bổng năm mới thì hiển thị sao để học sinh không hiểu nhầm?"***
   - *Trả lời:* "Trong dữ liệu bọn em có sẵn trạng thái `annual_reference` kèm mùa học `season` và đường dẫn thông báo gốc. Trên giao diện, Ly chỉ cần gắn một nhãn nhỏ kiểu *'Tham khảo mùa 2025–2026 • Thường mở vào Tháng 8–9'* là học sinh lớp 12 vừa xem để chuẩn bị sớm được, vừa biết rõ đó là số liệu tham khảo chính thống năm gần nhất."

4. **Khánh Ly (UX) hỏi: *"Các web học bổng lớn có phần mô tả rất chi tiết và hướng dẫn apply từng bước, dữ liệu của Team Data có đáp ứng được không?"***
   - *Trả lời:* "Dạ đáp ứng đầy đủ ạ. Ngoài các khối thông tin tự động (bảng nhiều bậc thưởng, điều kiện lọc, giấy tờ cần chuẩn bị, các đợt nộp), bảng `Scholarships` đã có sẵn **3 cột tùy chọn** là `DetailedDescription` (mô tả sâu), `ApplicationSteps` (hướng dẫn nộp từng bước `Bước 1 → Bước 2 → Bước 3`) và `ApplyUrl` (link form nộp riêng nếu khác link thông báo). Trong 22 mẫu hiện tại, **13 học bổng tự nộp đơn** đều đã có sẵn mô tả sâu và hướng dẫn từng bước, còn những học bổng trường tự xét khi nhập học thì để trống cho nhẹ."

5. **Anh PM hoặc Tiến Trình hỏi: *"Sao trong bảng `Scholarships` không lưu cột ai thu thập, ai duyệt như trong quy trình kiểm duyệt 4 mắt?"***
   - *Trả lời:* "Dạ bọn em tách rõ quy trình làm việc nội bộ với dữ liệu hiển thị cho người dùng web ạ. Nhật ký ai thu thập, ai duyệt chéo, ngày duyệt và ghi chú trang PDF được quản lý đầy đủ trên bảng Google Sheets nội bộ của Team Data; còn trên CSDL của `hocgi.vn` chỉ lưu gọn đúng 1 cột trạng thái `Verification` (`verified` / `needs_review` / `unverified`) để bảng sạch và nhẹ nhất cho Backend."
