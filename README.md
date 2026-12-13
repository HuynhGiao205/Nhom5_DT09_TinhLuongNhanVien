# ĐỀ TÀI DT09: QUẢN LÝ TÍNH LƯƠNG NHÂN VIÊN

**Nhóm thực hiện:** Nhóm 5  
**Hệ quản trị cơ sở dữ liệu:** PostgreSQL 18  
**Tên cơ sở dữ liệu:** `nhom5_dt09`

## 1. Giới thiệu

Đề tài xây dựng cơ sở dữ liệu quản lý tính lương nhân viên, hỗ trợ lưu trữ và xử lý các thông tin liên quan đến nhân viên, ngạch bậc, chấm công, phụ cấp, thuế thu nhập cá nhân và bảng lương.

Hệ thống sử dụng PostgreSQL để tổ chức dữ liệu, xây dựng các truy vấn, hàm, thủ tục và trigger nhằm hỗ trợ quá trình tính lương, kiểm tra tính hợp lệ và đảm bảo toàn vẹn dữ liệu.

## 2. Công nghệ sử dụng

- **DBMS:** PostgreSQL 18
- **Ngôn ngữ:** SQL, PL/pgSQL
- **Công cụ quản lý:** pgAdmin 4 hoặc PostgreSQL Query Tool
- **Công cụ dòng lệnh:** `psql`, `pg_dump`, `pg_restore`

## 3. Cấu trúc dự án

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

Sơ đồ ERD đầy đủ của cơ sở dữ liệu được lưu tại [ERD.md](ERD.md).

## 4. Cấu trúc cơ sở dữ liệu

Cơ sở dữ liệu gồm 8 bảng nghiệp vụ chính:

| STT | Tên bảng | Chức năng |
|---|---|---|
| 1 | `ngach_bac` | Quản lý ngạch và bậc lương |
| 2 | `nhan_vien` | Lưu thông tin nhân viên |
| 3 | `cham_cong` | Quản lý dữ liệu chấm công |
| 4 | `tham_so_luong` | Lưu các tham số tính lương |
| 5 | `phu_cap` | Quản lý danh mục phụ cấp |
| 6 | `nhan_vien_phu_cap` | Quản lý phụ cấp của nhân viên |
| 7 | `bieu_thue` | Quản lý biểu thuế thu nhập cá nhân |
| 8 | `bang_luong` | Lưu kết quả tính lương |

Ngoài ra, hệ thống có bảng `nhat_ky_bang_luong` để ghi nhận các thay đổi liên quan đến bảng lương.

## 5. Hướng dẫn cài đặt và chạy

### 5.1. Yêu cầu

- Cài đặt PostgreSQL 18.
- Có thể sử dụng pgAdmin 4 hoặc SQL Shell (psql).
- Đảm bảo PostgreSQL đang hoạt động.

### 5.2. Tạo cơ sở dữ liệu

Mở Query Tool kết nối đến database `postgres`, chạy:

```sql
CREATE DATABASE nhom5_dt09;
```

Sau đó kết nối Query Tool đến database `nhom5_dt09`.

### 5.3. Chạy các file SQL

Chạy lần lượt các file sau:

| Thứ tự | File SQL | Nội dung |
|---|---|---|
| 1 | `01_schema.sql` | Tạo bảng, khóa chính, khóa ngoại và các ràng buộc |
| 2 | `02_data.sql` | Thêm dữ liệu mẫu |
| 3 | `05_functions.sql` | Tạo các hàm xử lý tính lương |
| 4 | `04_procedures.sql` | Tạo các thủ tục nghiệp vụ |
| 5 | `06_triggers.sql` | Tạo trigger kiểm tra và bảo vệ dữ liệu |
| 6 | `03_queries_views.sql` | Thực hiện truy vấn và tạo các view, materialized view |
| 7 | `07_tests.sql` | Chạy các trường hợp kiểm thử |

**Lưu ý:** Chạy từng file và kiểm tra thông báo thực thi trước khi chuyển sang file tiếp theo.

### 5.4. Kiểm tra dữ liệu

Sau khi chạy các file SQL, có thể kiểm tra số lượng bản ghi của các bảng bằng truy vấn:

```sql
SELECT 'nhan_vien' AS ten_bang, COUNT(*) AS so_ban_ghi
FROM nhan_vien

UNION ALL

SELECT 'cham_cong', COUNT(*)
FROM cham_cong

UNION ALL

SELECT 'bang_luong', COUNT(*)
FROM bang_luong;
```

## 6. Các chức năng chính

### 6.1. Quản lý nhân viên
- Lưu trữ thông tin nhân viên.
- Quản lý ngạch, bậc lương.
- Kiểm tra tính hợp lệ của thông tin nhân viên.

### 6.2. Quản lý chấm công
- Lưu số ngày công, ngày nghỉ và giờ tăng ca.
- Kiểm tra tổng số ngày công và ngày nghỉ.
- Ngăn chặn dữ liệu chấm công không hợp lệ.

### 6.3. Quản lý phụ cấp và thuế
- Quản lý các loại phụ cấp.
- Gắn phụ cấp cho nhân viên.
- Quản lý biểu thuế thu nhập cá nhân.
- Tính thu nhập chịu thuế và thuế thu nhập cá nhân.

### 6.4. Tính lương
- Tính lương theo ngạch, bậc.
- Tính các khoản phụ cấp.
- Tính tiền tăng ca và các khoản khấu trừ.
- Tính thuế thu nhập cá nhân.
- Xác định số tiền thực lĩnh của nhân viên.

### 6.5. Kiểm soát dữ liệu
- Sử dụng khóa chính, khóa ngoại và các ràng buộc.
- Sử dụng trigger để kiểm tra và bảo vệ dữ liệu.
- Ghi nhận lịch sử thay đổi bảng lương.

## 7. Kiểm thử hệ thống

File `07_tests.sql` được sử dụng để kiểm tra:

- Tính toàn vẹn dữ liệu.
- Các ràng buộc khóa và dữ liệu duy nhất.
- Kiểm tra dữ liệu chấm công hợp lệ và không hợp lệ.
- Hoạt động của các hàm và thủ tục.
- Hoạt động của trigger.
- Các trường hợp kiểm thử tích hợp.

Khi chạy kiểm thử, cần theo dõi tab **Messages** để xác định các trường hợp PASS, FAIL hoặc lỗi phát sinh.

## 8. Sao lưu và khôi phục dữ liệu

Sử dụng PowerShell hoặc Command Prompt.

**Sao lưu:**

```powershell
& "C:\Program Files\PostgreSQL\18\bin\pg_dump.exe" -U postgres -d nhom5_dt09 -F c -f "backup_nhom5_dt09.backup"
```

**Khôi phục:**

Tạo database `nhom5_dt09` trước, sau đó chạy:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\pg_restore.exe" -U postgres -d nhom5_dt09 "backup_nhom5_dt09.backup"
```

## 9. Thành viên thực hiện

**Nhóm 5 – Đề tài DT09: Quản lý tính lương nhân viên**

Danh sách thành viên và nhiệm vụ được cập nhật theo bảng phân công của nhóm.

## 10. Repository

GitHub: https://github.com/HuynhGiao205/Nhom5_DT09_TinhLuongNhanVien

---

*Đề tài thực hiện trong học phần Hệ quản trị cơ sở dữ liệu (31241283).*  
*Đại học Đà Nẵng – Trường Đại học Sư phạm – Khoa Toán–Tin.*