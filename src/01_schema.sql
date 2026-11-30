-- =====================================================
-- DE TAI 09: TINH LUONG NHAN VIEN
-- Nhom 5 - Database: nhom5_dt09
-- PostgreSQL 18
-- =====================================================

-- 1. BANG NGACH BAC
CREATE TABLE ngach_bac (
    id_ngach_bac INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma_ngach VARCHAR(20) NOT NULL UNIQUE,
    ten_ngach VARCHAR(100) NOT NULL,
    bac INTEGER NOT NULL CHECK (bac > 0),
    he_so_luong NUMERIC(8,2) NOT NULL CHECK (he_so_luong > 0),
    UNIQUE (ma_ngach, bac)
);

-- 2. BANG NHAN VIEN
CREATE TABLE nhan_vien (
    id_nhan_vien INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma_nhan_vien VARCHAR(20) NOT NULL UNIQUE,
    ho_ten VARCHAR(100) NOT NULL,
    ngay_sinh DATE,
    gioi_tinh VARCHAR(10)
        CHECK (gioi_tinh IN ('Nam', 'Nu', 'Khac')),
    email VARCHAR(100) UNIQUE,
    ngay_vao_lam DATE NOT NULL,
    trang_thai VARCHAR(20) NOT NULL DEFAULT 'Dang lam'
        CHECK (trang_thai IN ('Dang lam', 'Tam nghi', 'Da nghi')),
    id_ngach_bac INTEGER NOT NULL,
    CONSTRAINT fk_nhan_vien_ngach_bac
        FOREIGN KEY (id_ngach_bac)
        REFERENCES ngach_bac(id_ngach_bac)
);

-- 3. BANG CHAM CONG
CREATE TABLE cham_cong (
    id_cham_cong INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_nhan_vien INTEGER NOT NULL,
    thang INTEGER NOT NULL CHECK (thang BETWEEN 1 AND 12),
    nam INTEGER NOT NULL CHECK (nam BETWEEN 2000 AND 2100),
    so_ngay_cong NUMERIC(5,2) NOT NULL DEFAULT 0
        CHECK (so_ngay_cong BETWEEN 0 AND 31),
    so_ngay_nghi NUMERIC(5,2) NOT NULL DEFAULT 0
        CHECK (so_ngay_nghi BETWEEN 0 AND 31),
    gio_tang_ca NUMERIC(6,2) NOT NULL DEFAULT 0
        CHECK (gio_tang_ca >= 0),
    UNIQUE (id_nhan_vien, thang, nam),
    FOREIGN KEY (id_nhan_vien)
        REFERENCES nhan_vien(id_nhan_vien)
);

-- 4. BANG THAM SO LUONG
CREATE TABLE tham_so_luong (
    id_tham_so INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma_tham_so VARCHAR(30) NOT NULL UNIQUE,
    ten_tham_so VARCHAR(100) NOT NULL,
    gia_tri NUMERIC(15,2) NOT NULL CHECK (gia_tri >= 0),
    don_vi VARCHAR(30),
    ngay_hieu_luc DATE NOT NULL,
    ngay_ket_thuc DATE,
    CHECK (
        ngay_ket_thuc IS NULL
        OR ngay_ket_thuc >= ngay_hieu_luc
    )
);

-- 5. BANG PHU CAP
CREATE TABLE phu_cap (
    id_phu_cap INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ma_phu_cap VARCHAR(20) NOT NULL UNIQUE,
    ten_phu_cap VARCHAR(100) NOT NULL,
    so_tien NUMERIC(15,2) NOT NULL CHECK (so_tien >= 0),
    mo_ta TEXT
);

-- 6. BANG NHAN VIEN - PHU CAP
CREATE TABLE nhan_vien_phu_cap (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_nhan_vien INTEGER NOT NULL,
    id_phu_cap INTEGER NOT NULL,
    ngay_bat_dau DATE NOT NULL,
    ngay_ket_thuc DATE,
    CHECK (
        ngay_ket_thuc IS NULL
        OR ngay_ket_thuc >= ngay_bat_dau
    ),
    FOREIGN KEY (id_nhan_vien)
        REFERENCES nhan_vien(id_nhan_vien),
    FOREIGN KEY (id_phu_cap)
        REFERENCES phu_cap(id_phu_cap)
);

-- 7. BANG BIEU THUE
CREATE TABLE bieu_thue (
    id_bieu_thue INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bac_thue INTEGER NOT NULL UNIQUE CHECK (bac_thue > 0),
    thu_nhap_tu NUMERIC(15,2) NOT NULL CHECK (thu_nhap_tu >= 0),
    thu_nhap_den NUMERIC(15,2),
    thue_suat NUMERIC(5,4) NOT NULL
        CHECK (thue_suat BETWEEN 0 AND 1),
    CHECK (
        thu_nhap_den IS NULL
        OR thu_nhap_den > thu_nhap_tu
    )
);

-- 8. BANG LUONG
CREATE TABLE bang_luong (
    id_bang_luong INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_nhan_vien INTEGER NOT NULL,
    thang INTEGER NOT NULL CHECK (thang BETWEEN 1 AND 12),
    nam INTEGER NOT NULL CHECK (nam BETWEEN 2000 AND 2100),
    luong_co_ban NUMERIC(15,2) NOT NULL DEFAULT 0
        CHECK (luong_co_ban >= 0),
    tong_phu_cap NUMERIC(15,2) NOT NULL DEFAULT 0
        CHECK (tong_phu_cap >= 0),
    luong_tang_ca NUMERIC(15,2) NOT NULL DEFAULT 0
        CHECK (luong_tang_ca >= 0),
    bao_hiem NUMERIC(15,2) NOT NULL DEFAULT 0
        CHECK (bao_hiem >= 0),
    thue_tncn NUMERIC(15,2) NOT NULL DEFAULT 0
        CHECK (thue_tncn >= 0),
    thuc_linh NUMERIC(15,2) NOT NULL DEFAULT 0,
    trang_thai VARCHAR(20) NOT NULL DEFAULT 'Chua chot'
        CHECK (trang_thai IN ('Chua chot', 'Da chot')),
    UNIQUE (id_nhan_vien, thang, nam),
    FOREIGN KEY (id_nhan_vien)
        REFERENCES nhan_vien(id_nhan_vien)
);

-- =====================================================
-- KET THUC TAO 8 BANG
-- =====================================================
