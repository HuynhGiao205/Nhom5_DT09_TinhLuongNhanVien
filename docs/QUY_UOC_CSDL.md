# QUY ƯỚC CỐ ĐỊNH CSDL, KIỂU DỮ LIỆU & QUY TẮC NGHIỆP VỤ (DT09)

Tài liệu này dùng để **cố định tên bảng, tên cột, kiểu dữ liệu và quy tắc nghiệp vụ** cho toàn bộ 7 thành viên Nhóm 5. Khi viết truy vấn (`03`), thủ tục (`04`), hàm (`05`), trigger (`06`) và kiểm thử (`07`), **phải dùng đúng chính tả các cột dưới đây**.

---

## 1. Danh sách bảng & Kiểu dữ liệu cố định (8 bảng)

### 1.1. `phong_ban` (Danh mục phòng ban)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_pb` | `VARCHAR(10)` | `PRIMARY KEY` | Mã phòng ban (VD: `PB_IT`, `PB_KT`) |
| `ten_pb` | `VARCHAR(100)` | `NOT NULL, UNIQUE` | Tên phòng ban |
| `mo_ta` | `TEXT` | | Mô tả chức năng phòng ban |

### 1.2. `ngach_bac` (Danh mục ngạch bậc / chức vụ)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_ngach` | `VARCHAR(10)` | `PRIMARY KEY` | Mã ngạch bậc (VD: `NV01`, `TP01`) |
| `ten_ngach` | `VARCHAR(100)` | `NOT NULL` | Tên chức vụ / ngạch bậc |
| `he_so_luong` | `NUMERIC(4,2)` | `NOT NULL, CHECK (he_so_luong > 0)` | Hệ số lương |
| `phu_cap_chuc_vu` | `NUMERIC(15,2)` | `NOT NULL, DEFAULT 0, CHECK (phu_cap_chuc_vu >= 0)` | Phụ cấp cố định theo chức vụ (VNĐ) |

### 1.3. `nhan_vien` (Hồ sơ nhân viên – $\ge 20$ dòng)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_nv` | `SERIAL` | `PRIMARY KEY` | Mã nhân viên tự tăng |
| `ho_ten` | `VARCHAR(100)` | `NOT NULL` | Họ và tên (dữ liệu giả lập) |
| `ngay_sinh` | `DATE` | `NOT NULL` | Ngày sinh |
| `gioi_tinh` | `VARCHAR(10)` | `CHECK (gioi_tinh IN ('Nam', 'Nu', 'Khac'))` | Giới tính |
| `ma_pb` | `VARCHAR(10)` | `NOT NULL, REFERENCES phong_ban(ma_pb)` | Thuộc phòng ban |
| `ma_ngach` | `VARCHAR(10)` | `NOT NULL, REFERENCES ngach_bac(ma_ngach)` | Ngạch bậc hiện tại |
| `so_nguoi_phu_thuoc` | `INT` | `NOT NULL, DEFAULT 0, CHECK (so_nguoi_phu_thuoc >= 0)` | Số người phụ thuộc tính giảm trừ |
| `ngay_vao_lam` | `DATE` | `NOT NULL, DEFAULT CURRENT_DATE` | Ngày vào làm |
| `trang_thai` | `VARCHAR(20)` | `NOT NULL, DEFAULT 'Dang lam', CHECK (trang_thai IN ('Dang lam', 'Tam nghi', 'Da nghi'))` | Trạng thái làm việc |

### 1.4. `bang_tham_so` (Tham số tính lương – KHÔNG hardcode)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_ts` | `VARCHAR(30)` | `PRIMARY KEY` | Mã tham số (xem mục 2) |
| `ten_ts` | `VARCHAR(150)` | `NOT NULL` | Tên mô tả tham số |
| `gia_tri` | `NUMERIC(18,4)` | `NOT NULL, CHECK (gia_tri >= 0)` | Giá trị số (tiền hoặc tỷ lệ) |
| `don_vi` | `VARCHAR(20)` | `NOT NULL` | `VND`, `TY_LE`, `NGAY`, `GIO` |
| `ngay_hieu_luc` | `DATE` | `NOT NULL` | Ngày bắt đầu áp dụng |
| `ghi_chu` | `TEXT` | | Nguồn văn bản quy định |

### 1.5. `bieu_thue_tncn` (Biểu thuế lũy tiến từng phần 7 bậc)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `bac_thue` | `INT` | `PRIMARY KEY, CHECK (bac_thue BETWEEN 1 AND 7)` | Bậc thuế từ 1 đến 7 |
| `thu_nhap_tu` | `NUMERIC(15,2)` | `NOT NULL, CHECK (thu_nhap_tu >= 0)` | Mức thu nhập tính thuế tối thiểu của bậc |
| `thu_nhap_den` | `NUMERIC(15,2)` | `CHECK (thu_nhap_den IS NULL OR thu_nhap_den > thu_nhap_tu)` | Mức trần (`NULL` cho bậc 7) |
| `thue_suat` | `NUMERIC(5,4)` | `NOT NULL, CHECK (thue_suat > 0 AND thue_suat <= 1)` | Thuế suất (VD: `0.05`, `0.10`...) |

### 1.6. `cham_cong` (Bảng giao dịch chấm công – $\ge 200$ dòng)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_cc` | `SERIAL` | `PRIMARY KEY` | Mã chấm công |
| `ma_nv` | `INT` | `NOT NULL, REFERENCES nhan_vien(ma_nv)` | Mã nhân viên |
| `thang` | `INT` | `NOT NULL, CHECK (thang BETWEEN 1 AND 12)` | Tháng chấm công |
| `nam` | `INT` | `NOT NULL, CHECK (nam >= 2020)` | Năm chấm công |
| `so_ngay_cong` | `NUMERIC(4,1)` | `NOT NULL, CHECK (so_ngay_cong BETWEEN 0 AND 31)` | Số ngày công thực tế |
| `gio_tang_ca` | `NUMERIC(5,1)` | `NOT NULL, DEFAULT 0, CHECK (gio_tang_ca >= 0)` | Số giờ làm thêm |
| *(Ràng buộc bảng)* | `UNIQUE (ma_nv, thang, nam)` | | Mỗi NV chỉ có 1 dòng chấm công/tháng |

### 1.7. `bang_luong` (Kết quả tính lương hàng tháng)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_bl` | `SERIAL` | `PRIMARY KEY` | Mã bảng lương |
| `ma_nv` | `INT` | `NOT NULL, REFERENCES nhan_vien(ma_nv)` | Mã nhân viên |
| `thang` | `INT` | `NOT NULL, CHECK (thang BETWEEN 1 AND 12)` | Tháng lương |
| `nam` | `INT` | `NOT NULL, CHECK (nam >= 2020)` | Năm lương |
| `luong_co_ban` | `NUMERIC(15,2)` | `NOT NULL, CHECK (luong_co_ban >= 0)` | Lương theo ngày công & hệ số |
| `phu_cap` | `NUMERIC(15,2)` | `NOT NULL, DEFAULT 0` | Phụ cấp chức vụ + khác |
| `tien_tang_ca` | `NUMERIC(15,2)` | `NOT NULL, DEFAULT 0` | Tiền làm thêm giờ |
| `tong_thu_nhap` | `NUMERIC(15,2)` | `NOT NULL` | `luong_co_ban + phu_cap + tien_tang_ca` |
| `tien_bao_hiem` | `NUMERIC(15,2)` | `NOT NULL` | Tổng BHXH + BHYT + BHTN |
| `giam_tru_gia_canh` | `NUMERIC(15,2)` | `NOT NULL` | Bản thân + người phụ thuộc |
| `thu_nhap_tinh_thue` | `NUMERIC(15,2)` | `NOT NULL, CHECK (thu_nhap_tinh_thue >= 0)` | Thu nhập chịu thuế sau giảm trừ |
| `thue_tncn` | `NUMERIC(15,2)` | `NOT NULL, CHECK (thue_tncn >= 0)` | Thuế TNCN lũy tiến từng phần |
| `thuc_linh` | `NUMERIC(15,2)` | `NOT NULL` | `tong_thu_nhap - tien_bao_hiem - thue_tncn` |
| `da_khoa_so` | `BOOLEAN` | `NOT NULL, DEFAULT FALSE` | `TRUE` = Đã chốt, cấm sửa/xóa |
| `ngay_lap` | `TIMESTAMP` | `NOT NULL, DEFAULT CURRENT_TIMESTAMP` | Thời điểm lập lương |
| *(Ràng buộc bảng)* | `UNIQUE (ma_nv, thang, nam)` | | Mỗi NV chỉ có 1 phiếu lương/tháng |

### 1.8. `lich_su_luong` (Bảng log phục vụ Trigger)
| Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `ma_ls` | `SERIAL` | `PRIMARY KEY` | Mã lịch sử |
| `ma_nv` | `INT` | `NOT NULL, REFERENCES nhan_vien(ma_nv)` | Nhân viên được thay đổi |
| `ngach_cu` | `VARCHAR(10)` | | Ngạch bậc cũ |
| `ngach_moi` | `VARCHAR(10)` | | Ngạch bậc mới |
| `ngay_thay_doi` | `TIMESTAMP` | `NOT NULL, DEFAULT CURRENT_TIMESTAMP` | Thời điểm thay đổi |
| `nguoi_thuc_hien` | `VARCHAR(50)` | `NOT NULL, DEFAULT CURRENT_USER` | Tài khoản DB thực hiện |

---

## 2. Bộ mã tham số chuẩn trong `bang_tham_so`
*(Nguồn tham khảo minh họa: Nghị định 73/2024/NĐ-CP và Luật Thuế TNCN hiện hành)*

| `ma_ts` | Giá trị đề xuất | Đơn vị | Ý nghĩa |
| :--- | :--- | :--- | :--- |
| `LUONG_CO_SO` | `2340000` | `VND` | Mức lương cơ sở |
| `NGAY_CONG_CHUAN` | `22` | `NGAY` | Số ngày công chuẩn trong tháng |
| `TY_LE_TANG_CA` | `1.5` | `TY_LE` | Hệ số nhân giờ làm thêm (150%) |
| `TY_LE_BHXH` | `0.08` | `TY_LE` | Bảo hiểm xã hội NLĐ đóng (8%) |
| `TY_LE_BHYT` | `0.015` | `TY_LE` | Bảo hiểm y tế NLĐ đóng (1.5%) |
| `TY_LE_BHTN` | `0.01` | `TY_LE` | Bảo hiểm thất nghiệp NLĐ đóng (1%) |
| `GIAM_TRU_BAN_THAN` | `11000000` | `VND` | Giảm trừ gia cảnh bản thân (11 triệu) |
| `GIAM_TRU_PHU_THUOC` | `4400000` | `VND` | Giảm trừ mỗi người phụ thuộc (4.4 triệu) |
| `GIO_TANG_CA_TOI_DA` | `40` | `GIO` | Trần giờ tăng ca tối đa/tháng |

---

## 3. Biểu thuế TNCN 7 bậc chuẩn (`bieu_thue_tncn`)
*(Theo Điều 22 Luật Thuế TNCN 2007, sửa đổi 2012 – đơn vị: VNĐ/tháng)*

| `bac_thue` | `thu_nhap_tu` | `thu_nhap_den` | `thue_suat` |
| :---: | :---: | :---: | :---: |
| 1 | `0` | `5000000` | `0.05` (5%) |
| 2 | `5000000` | `10000000` | `0.10` (10%) |
| 3 | `10000000` | `18000000` | `0.15` (15%) |
| 4 | `18000000` | `32000000` | `0.20` (20%) |
| 5 | `32000000` | `52000000` | `0.25` (25%) |
| 6 | `52000000` | `80000000` | `0.30` (30%) |
| 7 | `80000000` | `NULL` | `0.35` (35%) |

---

## 4. Danh sách Quy tắc nghiệp vụ (`R1` – `R8`)
*(Dùng để trích dẫn trực tiếp vào Báo cáo Chương 2 và Chương 4)*

- **R1:** Mỗi nhân viên thuộc đúng 1 phòng ban và hưởng lương theo 1 ngạch bậc; dữ liệu nhân viên phải hợp lệ trạng thái (`Dang lam`, `Tam nghi`, `Da nghi`).
- **R2:** Mỗi nhân viên chỉ có tối đa 1 bản ghi chấm công và 1 phiếu lương trong cùng một `(thang, nam)`.
- **R3:** Không được phép chấm công cho nhân viên có trạng thái `Da nghi`; số ngày công phải nằm trong `[0..31]` và giờ tăng ca không vượt quá `GIO_TANG_CA_TOI_DA`.
- **R4:** Mọi thông số tính lương (lương cơ sở, ngày công chuẩn, tỷ lệ BH, giảm trừ gia cảnh, biểu thuế) phải lấy từ bảng `bang_tham_so` và `bieu_thue_tncn`, tuyệt đối không hardcode.
- **R5:** Công thức tính lương:
  - `luong_co_ban = (LUONG_CO_SO * he_so_luong) * (so_ngay_cong / NGAY_CONG_CHUAN)`
  - `tien_tang_ca = ((LUONG_CO_SO * he_so_luong) / NGAY_CONG_CHUAN / 8) * TY_LE_TANG_CA * gio_tang_ca`
  - `tien_bao_hiem = (LUONG_CO_SO * he_so_luong) * (TY_LE_BHXH + TY_LE_BHYT + TY_LE_BHTN)`
  - `thu_nhap_tinh_thue = GREATEST(0, tong_thu_nhap - tien_bao_hiem - (GIAM_TRU_BAN_THAN + so_nguoi_phu_thuoc * GIAM_TRU_PHU_THUOC))`
- **R6:** Thuế TNCN được tính theo phương pháp lũy tiến từng phần dựa trên `bieu_thue_tncn`.
- **R7:** Bảng lương đã khóa sổ (`da_khoa_so = TRUE`) không được phép sửa (`UPDATE`) hoặc xóa (`DELETE`).
- **R8:** Mọi thay đổi ngạch bậc của nhân viên phải được tự động ghi vết vào bảng `lich_su_luong`.
