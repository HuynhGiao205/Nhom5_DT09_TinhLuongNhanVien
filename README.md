# HỆ THỐNG QUẢN LÝ TÍNH LƯƠNG NHÂN VIÊN

**Đồ án học phần: Hệ quản trị cơ sở dữ liệu (31241283)**

## 1. Giới thiệu đề tài

Hệ thống quản lý tính lương nhân viên được xây dựng nhằm hỗ trợ quản lý thông tin nhân viên, theo dõi chấm công, quản lý phụ cấp và tự động tính toán tiền lương hàng tháng.

Đề tài tập trung vận dụng các kiến thức về hệ quản trị cơ sở dữ liệu PostgreSQL, bao gồm thiết kế cơ sở dữ liệu quan hệ, truy vấn SQL, hàm, thủ tục, trigger, view, materialized view và kiểm thử dữ liệu.

Hệ thống sử dụng các bảng tham số để lưu trữ mức lương cơ sở, tỷ lệ tính lương, tỷ lệ bảo hiểm và biểu thuế. Nhờ đó, các giá trị phục vụ tính lương có thể được quản lý và điều chỉnh thông qua dữ liệu thay vì cố định trực tiếp trong công thức.

## 2. Mục tiêu đề tài

- Xây dựng cơ sở dữ liệu quản lý thông tin nhân viên và quá trình làm việc.
- Quản lý ngạch, bậc lương và hệ số lương.
- Theo dõi ngày công, ngày nghỉ và giờ làm thêm.
- Quản lý các khoản phụ cấp của nhân viên.
- Xây dựng chức năng tính thu nhập chịu thuế và thuế thu nhập cá nhân theo biểu thuế mô phỏng của đề tài.
- Tự động tính lương thực lĩnh hàng tháng.
- Đảm bảo tính toàn vẹn và nhất quán của dữ liệu.
- Kiểm thử kết quả tính lương bằng cách đối chiếu với kết quả tính toán thủ công.

## 3. Công nghệ sử dụng

| Công nghệ / Công cụ | Mục đích |
|---|---|
| PostgreSQL 18 | Hệ quản trị cơ sở dữ liệu |
| SQL | Định nghĩa và truy vấn dữ liệu |
| PL/pgSQL | Xây dựng hàm, thủ tục và trigger |
| pgAdmin 4 | Quản lý cơ sở dữ liệu và thực thi SQL |
| SQL Shell (psql) | Làm việc với PostgreSQL thông qua dòng lệnh |
| pg_dump | Sao lưu cơ sở dữ liệu |
| pg_restore | Phục hồi cơ sở dữ liệu |
| Git và GitHub | Quản lý mã nguồn và làm việc nhóm |

## 4. Cấu trúc thư mục

```text
Nhom5_DT09_TinhLuongNhanVien/
│
├── src/
│   ├── 01_schema.sql
│   ├── 02_data.sql
│   ├── 03_queries_views.sql
│   ├── 04_procedures.sql
│   ├── 05_functions.sql
│   ├── 06_triggers.sql
│   └── 07_tests.sql
│
├── ERD.md
└── README.md
```

**Ý nghĩa các tập tin SQL:**

| Tập tin | Nội dung |
|---|---|
| `01_schema.sql` | Tạo cơ sở dữ liệu, bảng, khóa chính, khóa ngoại, ràng buộc và chỉ mục |
| `02_data.sql` | Thêm dữ liệu mẫu cho hệ thống |
| `03_queries_views.sql` | Truy vấn SQL, JOIN, CTE, truy vấn con, hàm cửa sổ, VIEW và MATERIALIZED VIEW |
| `04_procedures.sql` | Xây dựng các thủ tục quản lý nhân viên, chấm công và tính lương |
| `05_functions.sql` | Xây dựng các hàm tính lương, phụ cấp, thuế và lương thực lĩnh |
| `06_triggers.sql` | Kiểm tra dữ liệu, bảo vệ kết quả tính lương và ghi nhận lịch sử thay đổi |
| `07_tests.sql` | Kiểm thử chức năng, tính toàn vẹn và đối chiếu kết quả |

## 5. Thiết kế cơ sở dữ liệu

Hệ thống gồm **8 bảng nghiệp vụ chính** và **1 bảng nhật ký phục vụ kiểm toán**.

### 5.1. Danh sách các bảng

| STT | Tên bảng | Chức năng |
|---|---|---|
| 1 | `ngach_bac` | Lưu thông tin ngạch, bậc và hệ số lương |
| 2 | `nhan_vien` | Quản lý thông tin nhân viên |
| 3 | `cham_cong` | Lưu thông tin chấm công theo tháng |
| 4 | `tham_so_luong` | Lưu các tham số phục vụ tính lương |
| 5 | `phu_cap` | Quản lý danh mục phụ cấp |
| 6 | `nhan_vien_phu_cap` | Liên kết nhân viên với các khoản phụ cấp |
| 7 | `bieu_thue` | Lưu các bậc thuế và thuế suất |
| 8 | `bang_luong` | Lưu kết quả tính lương hàng tháng |
| 9 | `nhat_ky_bang_luong` | Ghi nhận lịch sử thay đổi liên quan đến bảng lương |

### 5.2. Các mối quan hệ chính

- Một ngạch, bậc có thể áp dụng cho nhiều nhân viên.
- Một nhân viên có thể có nhiều bản ghi chấm công.
- Một nhân viên có thể có nhiều bản ghi lương theo từng tháng.
- Một nhân viên có thể nhận nhiều khoản phụ cấp và một khoản phụ cấp có thể áp dụng cho nhiều nhân viên.
- Các bảng tham số lương và biểu thuế cung cấp dữ liệu đầu vào cho quá trình tính toán.
- Bảng nhật ký lưu lại các thay đổi liên quan đến bảng lương.

Chi tiết mô hình thực thể – liên kết được trình bày trong tập tin `ERD.md`.

## 6. Các chức năng chính

### 6.1. Quản lý nhân viên

- Thêm nhân viên mới.
- Cập nhật thông tin nhân viên.
- Quản lý ngạch và bậc lương.
- Tra cứu thông tin nhân viên.

### 6.2. Quản lý chấm công

- Cập nhật số ngày công của nhân viên.
- Theo dõi ngày làm thêm.
- Lưu thông tin chấm công theo từng tháng.

### 6.3. Quản lý phụ cấp và tham số lương

- Quản lý danh mục phụ cấp.
- Gán phụ cấp cho nhân viên.
- Lưu mức lương cơ sở.
- Quản lý các tỷ lệ và tham số phục vụ tính lương.

### 6.4. Tính thuế thu nhập cá nhân

- Xác định thu nhập tính thuế.
- Áp dụng biểu thuế lũy tiến từng phần được khai báo trong bảng `bieu_thue`.
- Tính số thuế thu nhập cá nhân phải nộp.

**Lưu ý:** Biểu thuế trong cơ sở dữ liệu là dữ liệu mô phỏng phục vụ mục đích học tập và kiểm thử của đề tài, không được xem là biểu thuế pháp luật hiện hành.

### 6.5. Tính lương thực lĩnh

Quá trình tính lương được thực hiện dựa trên các thành phần:

- Lương theo ngạch, bậc.
- Tiền lương theo ngày công.
- Tiền làm thêm giờ.
- Các khoản phụ cấp.
- Các khoản khấu trừ bảo hiểm.
- Thuế thu nhập cá nhân.

Công thức tổng quát:

**Lương thực lĩnh = Tổng thu nhập − Các khoản khấu trừ − Thuế thu nhập cá nhân**

Các tham số phục vụ tính toán được truy xuất từ bảng dữ liệu tương ứng thay vì cố định toàn bộ trong công thức.

### 6.6. Kiểm soát và ghi nhận dữ liệu

- Sử dụng ràng buộc để đảm bảo tính hợp lệ của dữ liệu.
- Sử dụng trigger để kiểm tra và kiểm soát các thao tác liên quan.
- Ghi nhận lịch sử thay đổi bảng lương vào bảng nhật ký.
- Kiểm tra tính toàn vẹn trước và sau khi tính lương.

## 7. Hướng dẫn cài đặt và chạy chương trình

### 7.1. Yêu cầu môi trường

- PostgreSQL 18.
- pgAdmin 4 hoặc SQL Shell (psql).
- Các tập tin SQL trong thư mục `src`.

### 7.2. Tạo cơ sở dữ liệu

Mở pgAdmin 4, kết nối đến PostgreSQL 18.

Tạo cơ sở dữ liệu mới có tên:

```sql
CREATE DATABASE nhom5_dt09;
```

Sau khi tạo thành công, chọn cơ sở dữ liệu `nhom5_dt09` và mở **Query Tool**.

### 7.3. Thứ tự thực thi các tập tin SQL

Mở và thực thi lần lượt các tập tin theo thứ tự sau:

| Thứ tự | Tập tin | Mục đích |
|---|---|---|
| 1 | `01_schema.sql` | Tạo cấu trúc cơ sở dữ liệu |
| 2 | `02_data.sql` | Thêm dữ liệu mẫu |
| 3 | `03_queries_views.sql` | Tạo truy vấn và các khung nhìn |
| 4 | `05_functions.sql` | Tạo các hàm tính toán |
| 5 | `04_procedures.sql` | Tạo các thủ tục |
| 6 | `06_triggers.sql` | Tạo các trigger |
| 7 | `07_tests.sql` | Chạy kiểm thử tổng hợp |

**Lưu ý:** Cần thực hiện trên cơ sở dữ liệu mới, chưa có dữ liệu của đề tài để tránh xung đột khi tạo bảng và các đối tượng đã tồn tại.

### 7.4. Kiểm tra dữ liệu sau khi chạy

Có thể sử dụng các câu lệnh sau để kiểm tra số lượng dữ liệu:

```sql
SELECT COUNT(*) AS tong_nhan_vien
FROM nhan_vien;

SELECT COUNT(*) AS tong_ban_ghi_cham_cong
FROM cham_cong;

SELECT COUNT(*) AS tong_ban_ghi_bang_luong
FROM bang_luong;
```

Nếu các câu lệnh thực thi thành công và trả về dữ liệu, có thể tiếp tục kiểm tra các chức năng của hệ thống.

## 8. Các hàm và thủ tục tiêu biểu

### 8.1. Các hàm tính toán

| Tên hàm | Chức năng |
|---|---|
| `fn_lay_tham_so` | Lấy giá trị tham số phục vụ tính lương |
| `fn_luong_theo_ngach` | Tính lương theo ngạch, bậc |
| `fn_thu_nhap_tinh_thue` | Xác định thu nhập tính thuế |
| `fn_tinh_thue_tncn` | Tính thuế thu nhập cá nhân |
| `fn_tinh_tong_phu_cap` | Tính tổng phụ cấp |
| `fn_tinh_luong` | Tính các thành phần tiền lương |
| `fn_luong_thuc_linh` | Tính số tiền nhân viên thực nhận |
| `fn_chot_bang_luong` | Hỗ trợ chốt bảng lương |

### 8.2. Các thủ tục

| Tên thủ tục | Chức năng |
|---|---|
| `sp_them_nhan_vien` | Thêm nhân viên |
| `sp_cap_nhat_cham_cong` | Cập nhật thông tin chấm công |
| `sp_tinh_luong_thang` | Tính lương theo tháng |
| `sp_chot_trang_thai_bang_luong` | Cập nhật trạng thái bảng lương |

### 8.3. Truy vấn và khung nhìn

Tập tin `03_queries_views.sql` triển khai các nội dung:

- Truy vấn dữ liệu cơ bản.
- Kết hợp nhiều bảng bằng JOIN.
- Truy vấn con.
- CTE.
- GROUP BY và HAVING.
- Hàm cửa sổ.
- VIEW `v_phieu_luong_chi_tiet`.
- MATERIALIZED VIEW `mv_bao_cao_quy_luong_thang`.

## 9. Kiểm thử và đánh giá

Các trường hợp kiểm thử được xây dựng trong tập tin `07_tests.sql`.

Nội dung kiểm thử gồm:

- Kiểm tra các hàm tính lương.
- Kiểm tra các thủ tục nghiệp vụ.
- Kiểm tra hoạt động của trigger.
- Kiểm tra tính toàn vẹn dữ liệu.
- Đối chiếu kết quả tính lương.
- Kiểm tra các chức năng liên quan đến sao lưu và phục hồi.

### 9.1. Đối chiếu kết quả tính lương

Đề tài thực hiện so sánh kết quả tính toán thủ công với kết quả do hệ thống trả về trên ít nhất 5 nhân viên.

| Mã nhân viên | Kết quả tính lương |
|---|---:|
| NV002 | 5.110.655 VNĐ |
| NV003 | 5.831.062,50 VNĐ |
| NV005 | 8.261.612,50 VNĐ |
| NV006 | 9.782.200 VNĐ |
| NV007 | 4.603.865 VNĐ |

Kết quả đối chiếu tại bộ dữ liệu kiểm thử của đề tài cho thấy chênh lệch giữa hai phương pháp bằng 0.

Điều này chứng minh các hàm tính toán cho kết quả nhất quán với kết quả tính thủ công trên các trường hợp đã kiểm thử.

## 10. Sao lưu và phục hồi cơ sở dữ liệu

### 10.1. Sao lưu

Có thể sử dụng công cụ `pg_dump` để sao lưu cơ sở dữ liệu:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\pg_dump.exe" `
  -U postgres `
  -d nhom5_dt09 `
  -F c `
  -f "backup_nhom5_dt09.backup"
```

Sau khi thực thi, nhập mật khẩu tài khoản PostgreSQL nếu được yêu cầu.

Tập tin `backup_nhom5_dt09.backup` sẽ được tạo tại thư mục làm việc hiện tại.

### 10.2. Phục hồi

Để kiểm tra khả năng phục hồi, nên tạo một cơ sở dữ liệu thử nghiệm riêng:

```sql
CREATE DATABASE nhom5_dt09_restore;
```

Sau đó thực hiện:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\pg_restore.exe" `
  -U postgres `
  -d nhom5_dt09_restore `
  "backup_nhom5_dt09.backup"
```

Sau khi phục hồi, kiểm tra lại các bảng và dữ liệu để xác nhận quá trình thực hiện thành công.

## 11. Phân công công việc

| Thành viên | Họ và tên | Nội dung phụ trách |
|---|---|---|
| TV1 | Huỳnh Thị Giao Giao | Thiết kế cơ sở dữ liệu, bảng, khóa và ràng buộc |
| TV2 | Nguyễn Nhật Ánh Hồng | Xây dựng và nhập dữ liệu mẫu |
| TV3 | Đào Thị Yên Quỳnh | Truy vấn SQL, VIEW và MATERIALIZED VIEW |
| TV4 | Hoàng Nguyễn Quỳnh Như | Xây dựng các thủ tục |
| TV5 | Phạm Thị Thúy Quỳnh | Xây dựng các hàm tính lương và thuế |
| TV6 | Nguyễn Khánh Hưng | Xây dựng trigger và kiểm soát dữ liệu |
| TV7 | Tô Văn Sơn | Kiểm thử, đối chiếu và sao lưu – phục hồi |

## 12. Thông tin nhóm thực hiện

- **Nhóm:** Nhóm 5
- **Lớp:** DT09
- **Học phần:** Hệ quản trị cơ sở dữ liệu (31241283)
- **Trường:** Đại học Đà Nẵng – Trường Đại học Sư phạm
- **Khoa:** Toán – Tin
- **GitHub Repository:** https://github.com/HuynhGiao205/Nhom5_DT09_TinhLuongNhanVien

---

**© 2026 – Nhóm 5 – Đồ án học phần Hệ quản trị cơ sở dữ liệu.**