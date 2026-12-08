# ERD - Hệ thống quản lý tính lương nhân viên

```mermaid
erDiagram
    NGACH_BAC {
        BIGINT id_ngach_bac PK
        VARCHAR_20 ma_ngach
        VARCHAR_100 ten_ngach
        SMALLINT bac
        NUMERIC_8_3 he_so_luong
        TEXT mo_ta
        TIMESTAMP ngay_tao
    }

    NHAN_VIEN {
        VARCHAR_20 ma_nhan_vien PK
        VARCHAR_150 ho_ten
        DATE ngay_sinh
        VARCHAR_10 gioi_tinh
        VARCHAR_150 email
        VARCHAR_20 so_dien_thoai
        TEXT dia_chi
        DATE ngay_vao_lam
        BIGINT id_ngach_bac FK
        VARCHAR_20 trang_thai
        TIMESTAMP ngay_tao
        TIMESTAMP ngay_cap_nhat
    }

    CHAM_CONG {
        BIGINT id_cham_cong PK
        VARCHAR_20 ma_nhan_vien FK
        SMALLINT thang
        SMALLINT nam
        NUMERIC_5_2 so_ngay_cong
        NUMERIC_5_2 so_ngay_nghi
        NUMERIC_7_2 gio_tang_ca
        TEXT ghi_chu
        TIMESTAMP ngay_tao
        TIMESTAMP ngay_cap_nhat
    }

    THAM_SO_LUONG {
        BIGINT id_tham_so PK
        VARCHAR_50 ma_tham_so
        VARCHAR_150 ten_tham_so
        NUMERIC_18_4 gia_tri
        VARCHAR_50 don_vi
        DATE ngay_hieu_luc
        DATE ngay_het_hieu_luc
        TEXT mo_ta
        TIMESTAMP ngay_tao
    }

    PHU_CAP {
        BIGINT id_phu_cap PK
        VARCHAR_30 ma_phu_cap
        VARCHAR_150 ten_phu_cap
        VARCHAR_20 loai_tinh
        NUMERIC_18_2 gia_tri
        TEXT mo_ta
        BOOLEAN trang_thai
        TIMESTAMP ngay_tao
    }

    NHAN_VIEN_PHU_CAP {
        BIGINT id_nhan_vien_phu_cap PK
        VARCHAR_20 ma_nhan_vien FK
        BIGINT id_phu_cap FK
        DATE ngay_bat_dau
        DATE ngay_ket_thuc
        NUMERIC_18_2 gia_tri_ap_dung
        TEXT ghi_chu
        TIMESTAMP ngay_tao
    }

    BIEU_THUE {
        BIGINT id_bieu_thue PK
        VARCHAR_30 ma_bieu_thue
        SMALLINT bac_thue
        NUMERIC_18_2 nguong_duoi
        NUMERIC_18_2 nguong_tren
        NUMERIC_5_2 thue_suat
        DATE ngay_hieu_luc
        DATE ngay_het_hieu_luc
        TEXT mo_ta
        TIMESTAMP ngay_tao
    }

    BANG_LUONG {
        BIGINT id_bang_luong PK
        VARCHAR_20 ma_nhan_vien FK
        SMALLINT thang
        SMALLINT nam
        NUMERIC_18_2 luong_co_ban
        NUMERIC_18_2 tien_tang_ca
        NUMERIC_18_2 tong_phu_cap
        NUMERIC_18_2 tong_thu_nhap
        NUMERIC_18_2 bao_hiem
        NUMERIC_18_2 thu_nhap_tinh_thue
        NUMERIC_18_2 thue_tncn
        NUMERIC_18_2 khau_tru_khac
        NUMERIC_18_2 luong_thuc_linh
        VARCHAR_20 trang_thai
        TIMESTAMP ngay_tinh_luong
        TEXT ghi_chu
    }

    NHAT_KY_BANG_LUONG {
        BIGINT id_nhat_ky PK
        VARCHAR_20 ma_nhan_vien
        SMALLINT thang
        SMALLINT nam
        VARCHAR_10 hanh_dong
        VARCHAR_20 trang_thai_cu
        VARCHAR_20 trang_thai_moi
        NUMERIC_18_2 luong_thuc_linh_cu
        NUMERIC_18_2 luong_thuc_linh_moi
        VARCHAR_100 nguoi_thuc_hien
        TIMESTAMP thoi_gian
    }

    NGACH_BAC ||--o{ NHAN_VIEN : "có"
    NHAN_VIEN ||--o{ CHAM_CONG : "có"
    NHAN_VIEN ||--o{ NHAN_VIEN_PHU_CAP : "được gán"
    PHU_CAP ||--o{ NHAN_VIEN_PHU_CAP : "áp dụng cho"
    NHAN_VIEN ||--o{ BANG_LUONG : "nhận"
    NHAN_VIEN o|--o{ NHAT_KY_BANG_LUONG : "tham chiếu logic"
```
