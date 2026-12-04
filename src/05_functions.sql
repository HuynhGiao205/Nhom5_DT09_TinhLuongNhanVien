-- ============================================================
-- DE TAI DT09: QUAN LY TINH LUONG NHAN VIEN
-- FILE: src/tv5-functions/05_functions.sql
-- TAC GIA: PHAM THI THUY QUYNH (TV5 - FUNCTIONS)
-- HE QTCSDL: POSTGRESQL 18
-- ============================================================
-- Chay tren database nhom5_dt09, SAU KHI da chay 01_schema.sql
-- va 02_data.sql (du lieu mau cua TV2).
--
-- Cac ham trong file:
--   1. fn_lay_tham_so          STABLE     tra ve 1 gia tri
--   2. fn_luong_theo_ngach     STABLE     tra ve 1 gia tri
--   3. fn_thu_nhap_tinh_thue   IMMUTABLE  tra ve 1 gia tri (tinh thuan tuy)
--   4. fn_tinh_thue_tncn       STABLE     thue luy tien tu bang bieu_thue
--   5. fn_tinh_tong_phu_cap    STABLE     tong phu cap trong thang
--   6. fn_tinh_luong           STABLE     tra ve BANG (chi tiet 1 phieu luong)
--   7. fn_luong_thuc_linh      STABLE     tra ve luong thuc linh
--   8. fn_chot_bang_luong      VOLATILE   ghi ket qua vao bang_luong
--
-- Ma tham so dong bo voi bang tham_so_luong cua TV2 (02_data.sql):
--   LUONG_CO_SO, HE_SO_TANG_CA, SO_GIO_CHUAN,
--   TY_LE_BH_NV (don vi %, vi du 10.5 = 10.5%),
--   GIAM_TRU_BAN_THAN, GIAM_TRU_NGUOI_PHU_THUOC (VND/thang).
--   (Rieng NGAY_CONG_CHUAN tu dong mac dinh 26 neu chua khai bao trong DB).
--
-- Gia dinh nghiep vu (bao cao can ghi ro):
--   - Luong theo ngach = he_so_luong * LUONG_CO_SO.
--   - Luong co ban thang = luong theo ngach * so_ngay_cong / NGAY_CONG_CHUAN.
--   - Tien tang ca = luong 1 gio * gio_tang_ca * HE_SO_TANG_CA,
--     luong 1 gio = luong theo ngach / (NGAY_CONG_CHUAN * SO_GIO_CHUAN).
--   - Bao hiem tinh tren luong theo ngach (TY_LE_BH_NV%).
--   - Thu nhap tinh thue = tong thu nhap - bao hiem - giam tru ban than
--     - giam tru nguoi phu thuoc * so nguoi phu thuoc.
--   - Schema chua co bang nguoi phu thuoc nen so nguoi phu thuoc la
--     tham so cua ham (mac dinh 0).
--   - Tien lam tron den 1 dong (ROUND(..., 0)).
-- ============================================================

BEGIN;

-- ============================================================
-- 1. fn_lay_tham_so (STABLE)
-- Lay gia tri tham so dang hieu luc tai mot ngay.
-- STABLE: doc bang nhung khong ghi, ket qua on dinh trong 1 cau lenh.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_lay_tham_so(
    p_ma_tham_so VARCHAR,
    p_ngay DATE DEFAULT CURRENT_DATE
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_gia_tri NUMERIC;
BEGIN
    SELECT ts.gia_tri
    INTO v_gia_tri
    FROM tham_so_luong ts
    WHERE ts.ma_tham_so = p_ma_tham_so
      AND ts.ngay_hieu_luc <= p_ngay
      AND (ts.ngay_het_hieu_luc IS NULL OR ts.ngay_het_hieu_luc >= p_ngay)
    ORDER BY ts.ngay_hieu_luc DESC
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Khong tim thay tham so % hieu luc vao ngay %',
            p_ma_tham_so, p_ngay
            USING ERRCODE = 'no_data_found';
    END IF;

    RETURN v_gia_tri;
END;
$$;

-- ============================================================
-- 2. fn_luong_theo_ngach (STABLE)
-- Luong theo ngach/bac cua nhan vien = he_so_luong * LUONG_CO_SO.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_luong_theo_ngach(
    p_ma_nhan_vien VARCHAR,
    p_ngay DATE DEFAULT CURRENT_DATE
)
RETURNS NUMERIC
LANGUAGE sql
STABLE
AS $$
    SELECT nb.he_so_luong * fn_lay_tham_so('LUONG_CO_SO', p_ngay)
    FROM nhan_vien nv
    JOIN ngach_bac nb ON nb.id_ngach_bac = nv.id_ngach_bac
    WHERE nv.ma_nhan_vien = p_ma_nhan_vien;
$$;

-- ============================================================
-- 3. fn_thu_nhap_tinh_thue (IMMUTABLE)
-- Ham thuan tuy: cung dau vao luon cho cung ket qua, khong doc bang,
-- nen duoc khai bao IMMUTABLE.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_thu_nhap_tinh_thue(
    p_tong_thu_nhap NUMERIC,
    p_bao_hiem NUMERIC,
    p_giam_tru_ban_than NUMERIC,
    p_giam_tru_phu_thuoc NUMERIC DEFAULT 0,
    p_so_nguoi_phu_thuoc INTEGER DEFAULT 0
)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT GREATEST(
        0,
        COALESCE(p_tong_thu_nhap, 0)
        - COALESCE(p_bao_hiem, 0)
        - COALESCE(p_giam_tru_ban_than, 0)
        - COALESCE(p_giam_tru_phu_thuoc, 0) * COALESCE(p_so_nguoi_phu_thuoc, 0)
    );
$$;

-- ============================================================
-- 4. fn_tinh_thue_tncn (STABLE)
-- Thue thu nhap ca nhan theo bieu thue luy tien trong bang bieu_thue.
-- Moi bac: phan thu nhap nam trong [nguong_duoi, nguong_tren] nhan
-- thue_suat%. nguong_tren NULL = khong gioi han.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_tinh_thue_tncn(
    p_thu_nhap_tinh_thue NUMERIC,
    p_ngay DATE DEFAULT CURRENT_DATE
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_ma_bieu_thue VARCHAR(30);
    v_ngay_hieu_luc DATE;
    v_thue NUMERIC;
BEGIN
    IF p_thu_nhap_tinh_thue IS NULL OR p_thu_nhap_tinh_thue <= 0 THEN
        RETURN 0;
    END IF;

    SELECT bt.ma_bieu_thue, bt.ngay_hieu_luc
    INTO v_ma_bieu_thue, v_ngay_hieu_luc
    FROM bieu_thue bt
    WHERE bt.ngay_hieu_luc <= p_ngay
      AND (bt.ngay_het_hieu_luc IS NULL OR bt.ngay_het_hieu_luc >= p_ngay)
    ORDER BY bt.ngay_hieu_luc DESC, bt.ma_bieu_thue
    LIMIT 1;

    IF v_ma_bieu_thue IS NULL THEN
        RAISE EXCEPTION 'Khong co bieu thue hieu luc vao ngay %', p_ngay
            USING ERRCODE = 'no_data_found';
    END IF;

    SELECT COALESCE(SUM(
               GREATEST(
                   0,
                   LEAST(p_thu_nhap_tinh_thue,
                         COALESCE(bt.nguong_tren, p_thu_nhap_tinh_thue))
                   - bt.nguong_duoi
               ) * bt.thue_suat / 100
           ), 0)
    INTO v_thue
    FROM bieu_thue bt
    WHERE bt.ma_bieu_thue = v_ma_bieu_thue
      AND bt.ngay_hieu_luc = v_ngay_hieu_luc;

    RETURN ROUND(v_thue, 0);
END;
$$;

-- ============================================================
-- 5. fn_tinh_tong_phu_cap (STABLE)
-- Tong phu cap cua nhan vien trong thang/nam.
-- CO_DINH: so tien. PHAN_TRAM: % cua luong theo ngach.
-- gia_tri_ap_dung (neu co) uu tien hon gia_tri mac dinh cua phu_cap.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_tinh_tong_phu_cap(
    p_ma_nhan_vien VARCHAR,
    p_thang INTEGER,
    p_nam INTEGER
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_dau_thang DATE := make_date(p_nam, p_thang, 1);
    v_cuoi_thang DATE := (make_date(p_nam, p_thang, 1)
                          + INTERVAL '1 month - 1 day')::DATE;
    v_luong_ngach NUMERIC;
    v_tong NUMERIC;
BEGIN
    v_luong_ngach := COALESCE(fn_luong_theo_ngach(p_ma_nhan_vien, v_cuoi_thang), 0);

    SELECT COALESCE(SUM(
               CASE pc.loai_tinh
                   WHEN 'PHAN_TRAM'
                       THEN v_luong_ngach * COALESCE(nvp.gia_tri_ap_dung, pc.gia_tri) / 100
                   ELSE COALESCE(nvp.gia_tri_ap_dung, pc.gia_tri)
               END
           ), 0)
    INTO v_tong
    FROM nhan_vien_phu_cap nvp
    JOIN phu_cap pc ON pc.id_phu_cap = nvp.id_phu_cap
    WHERE nvp.ma_nhan_vien = p_ma_nhan_vien
      AND pc.trang_thai IS TRUE
      AND nvp.ngay_bat_dau <= v_cuoi_thang
      AND (nvp.ngay_ket_thuc IS NULL OR nvp.ngay_ket_thuc >= v_dau_thang);

    RETURN ROUND(v_tong, 0);
END;
$$;

-- ============================================================
-- 6. fn_tinh_luong (STABLE) - HAM TRA VE BANG
-- Tinh chi tiet phieu luong 1 nhan vien, cac cot khop bang_luong.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_tinh_luong(
    p_ma_nhan_vien VARCHAR,
    p_thang INTEGER,
    p_nam INTEGER,
    p_so_nguoi_phu_thuoc INTEGER DEFAULT 0,
    p_khau_tru_khac NUMERIC DEFAULT 0
)
RETURNS TABLE (
    ma_nhan_vien VARCHAR,
    thang INTEGER,
    nam INTEGER,
    luong_co_ban NUMERIC,
    tien_tang_ca NUMERIC,
    tong_phu_cap NUMERIC,
    tong_thu_nhap NUMERIC,
    bao_hiem NUMERIC,
    thu_nhap_tinh_thue NUMERIC,
    thue_tncn NUMERIC,
    khau_tru_khac NUMERIC,
    luong_thuc_linh NUMERIC
)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_cuoi_thang DATE := (make_date(p_nam, p_thang, 1)
                          + INTERVAL '1 month - 1 day')::DATE;
    v_luong_ngach NUMERIC;
    v_ngay_cong NUMERIC;
    v_gio_tang_ca NUMERIC;
    v_ngay_cong_chuan NUMERIC;
    v_so_gio_chuan NUMERIC;
    v_he_so_tang_ca NUMERIC;
    v_ty_le_bh NUMERIC;
    v_luong_co_ban NUMERIC;
    v_tien_tang_ca NUMERIC;
    v_tong_phu_cap NUMERIC;
    v_tong_thu_nhap NUMERIC;
    v_bao_hiem NUMERIC;
    v_tn_tinh_thue NUMERIC;
    v_thue NUMERIC;
    v_khau_tru_khac NUMERIC := COALESCE(p_khau_tru_khac, 0);
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM nhan_vien nv WHERE nv.ma_nhan_vien = p_ma_nhan_vien
    ) THEN
        RAISE EXCEPTION 'Khong tim thay nhan vien %', p_ma_nhan_vien
            USING ERRCODE = 'no_data_found';
    END IF;

    v_luong_ngach := fn_luong_theo_ngach(p_ma_nhan_vien, v_cuoi_thang);

    SELECT COALESCE(cc.so_ngay_cong, 0), COALESCE(cc.gio_tang_ca, 0)
    INTO v_ngay_cong, v_gio_tang_ca
    FROM cham_cong cc
    WHERE cc.ma_nhan_vien = p_ma_nhan_vien
      AND cc.thang = p_thang
      AND cc.nam = p_nam;

    IF NOT FOUND THEN
        v_ngay_cong := 0;
        v_gio_tang_ca := 0;
    END IF;

    -- Lay NGAY_CONG_CHUAN (mac dinh 26 neu TV2 chua khai bao trong tham_so_luong)
    BEGIN
        v_ngay_cong_chuan := fn_lay_tham_so('NGAY_CONG_CHUAN', v_cuoi_thang);
    EXCEPTION WHEN no_data_found THEN
        v_ngay_cong_chuan := 26;
    END;

    -- Lay SO_GIO_CHUAN tu TV2 (mac dinh 8 gio/ngay)
    BEGIN
        v_so_gio_chuan := fn_lay_tham_so('SO_GIO_CHUAN', v_cuoi_thang);
    EXCEPTION WHEN no_data_found THEN
        v_so_gio_chuan := 8;
    END;

    v_he_so_tang_ca := fn_lay_tham_so('HE_SO_TANG_CA', v_cuoi_thang);

    v_luong_co_ban := ROUND(v_luong_ngach * v_ngay_cong / v_ngay_cong_chuan, 0);
    v_tien_tang_ca := ROUND(
        v_luong_ngach / (v_ngay_cong_chuan * v_so_gio_chuan) * v_gio_tang_ca * v_he_so_tang_ca, 0);
    v_tong_phu_cap := fn_tinh_tong_phu_cap(p_ma_nhan_vien, p_thang, p_nam);
    v_tong_thu_nhap := v_luong_co_ban + v_tien_tang_ca + v_tong_phu_cap;

    -- Dong bo ma TY_LE_BH_NV voi TV2 (gia tri 10.5 = 10.5%)
    v_ty_le_bh := fn_lay_tham_so('TY_LE_BH_NV', v_cuoi_thang);
    v_bao_hiem := ROUND(v_luong_ngach * v_ty_le_bh / 100, 0);

    -- Dong bo ma GIAM_TRU_NGUOI_PHU_THUOC voi TV2
    v_tn_tinh_thue := fn_thu_nhap_tinh_thue(
        v_tong_thu_nhap,
        v_bao_hiem,
        fn_lay_tham_so('GIAM_TRU_BAN_THAN', v_cuoi_thang),
        fn_lay_tham_so('GIAM_TRU_NGUOI_PHU_THUOC', v_cuoi_thang),
        p_so_nguoi_phu_thuoc
    );
    v_thue := fn_tinh_thue_tncn(v_tn_tinh_thue, v_cuoi_thang);

    RETURN QUERY
    SELECT p_ma_nhan_vien::VARCHAR,
           p_thang,
           p_nam,
           v_luong_co_ban,
           v_tien_tang_ca,
           v_tong_phu_cap,
           v_tong_thu_nhap,
           v_bao_hiem,
           v_tn_tinh_thue,
           v_thue,
           v_khau_tru_khac,
           GREATEST(0, v_tong_thu_nhap - v_bao_hiem - v_thue - v_khau_tru_khac);
END;
$$;

-- ============================================================
-- 7. fn_luong_thuc_linh (STABLE)
-- Ham tra ve 1 gia tri: luong thuc linh = tong thu nhap - bao hiem
-- - thue TNCN - khau tru khac.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_luong_thuc_linh(
    p_ma_nhan_vien VARCHAR,
    p_thang INTEGER,
    p_nam INTEGER,
    p_so_nguoi_phu_thuoc INTEGER DEFAULT 0,
    p_khau_tru_khac NUMERIC DEFAULT 0
)
RETURNS NUMERIC
LANGUAGE sql
STABLE
AS $$
    SELECT f.luong_thuc_linh
    FROM fn_tinh_luong(p_ma_nhan_vien, p_thang, p_nam,
                       p_so_nguoi_phu_thuoc, p_khau_tru_khac) AS f;
$$;

-- ============================================================
-- 8. fn_chot_bang_luong (VOLATILE)
-- Tinh luong cho moi nhan vien DANG_LAM co cham cong trong thang va
-- ghi vao bang_luong (them moi hoac cap nhat dong dang o trang thai
-- NHAP). Tra ve so dong da ghi.
-- VOLATILE: ham co ghi du lieu (INSERT/UPDATE).
-- ============================================================

CREATE OR REPLACE FUNCTION fn_chot_bang_luong(
    p_thang INTEGER,
    p_nam INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
VOLATILE
AS $$
DECLARE
    v_so_dong INTEGER;
BEGIN
    INSERT INTO bang_luong (
        ma_nhan_vien, thang, nam, luong_co_ban, tien_tang_ca,
        tong_phu_cap, tong_thu_nhap, bao_hiem, thu_nhap_tinh_thue,
        thue_tncn, khau_tru_khac, luong_thuc_linh, trang_thai,
        ngay_tinh_luong
    )
    SELECT f.ma_nhan_vien, f.thang, f.nam, f.luong_co_ban, f.tien_tang_ca,
           f.tong_phu_cap, f.tong_thu_nhap, f.bao_hiem, f.thu_nhap_tinh_thue,
           f.thue_tncn, f.khau_tru_khac, f.luong_thuc_linh, 'NHAP',
           CURRENT_TIMESTAMP
    FROM nhan_vien nv
    CROSS JOIN LATERAL fn_tinh_luong(nv.ma_nhan_vien, p_thang, p_nam) AS f
    WHERE nv.trang_thai = 'DANG_LAM'
      AND EXISTS (
          SELECT 1
          FROM cham_cong cc
          WHERE cc.ma_nhan_vien = nv.ma_nhan_vien
            AND cc.thang = p_thang
            AND cc.nam = p_nam
      )
    ON CONFLICT (ma_nhan_vien, thang, nam) DO UPDATE
    SET luong_co_ban = EXCLUDED.luong_co_ban,
        tien_tang_ca = EXCLUDED.tien_tang_ca,
        tong_phu_cap = EXCLUDED.tong_phu_cap,
        tong_thu_nhap = EXCLUDED.tong_thu_nhap,
        bao_hiem = EXCLUDED.bao_hiem,
        thu_nhap_tinh_thue = EXCLUDED.thu_nhap_tinh_thue,
        thue_tncn = EXCLUDED.thue_tncn,
        khau_tru_khac = EXCLUDED.khau_tru_khac,
        luong_thuc_linh = EXCLUDED.luong_thuc_linh,
        ngay_tinh_luong = CURRENT_TIMESTAMP
    WHERE bang_luong.trang_thai = 'NHAP';

    GET DIAGNOSTICS v_so_dong = ROW_COUNT;
    RETURN v_so_dong;
END;
$$;

COMMIT;

-- ============================================================
-- KIEM THU VA DOI CHIEU KET QUA
-- Chay tung khoi lenh duoi day (boi den roi bam mui ten xanh).
-- ============================================================

-- A. Kiem tra danh sach ham da tao va kieu VOLATILE/STABLE/IMMUTABLE
--    (provolatile: i = IMMUTABLE, s = STABLE, v = VOLATILE)
-- SELECT proname, provolatile
-- FROM pg_proc
-- WHERE proname LIKE 'fn\_%'
-- ORDER BY proname;

-- B. Kiem tra ma tham so co trong du lieu cua TV2
-- SELECT DISTINCT ma_tham_so FROM tham_so_luong ORDER BY 1;

-- C. Doi chieu thue luy tien voi tinh tay (bieu thue TNCN_MAU_2026 cua TV2:
--    5%, 10%, 15%, 20%, 25% voi cac moc 5tr, 10tr, 18tr, 32tr).
--    Thu nhap tinh thue 30.000.000:
--      5.000.000*5% + 5.000.000*10% + 8.000.000*15% + 12.000.000*20%
--      = 250.000 + 500.000 + 1.200.000 + 2.400.000 = 4.350.000
-- SELECT fn_tinh_thue_tncn(30000000, DATE '2026-06-30') AS thue_ham,
--        4350000 AS thue_tinh_tay;

-- D. Xem phieu luong 1 nhan vien (du lieu mau TV2 co cham cong thang 1..6/2026)
-- SELECT * FROM fn_tinh_luong('NV001', 1, 2026);
-- SELECT fn_luong_thuc_linh('NV001', 1, 2026, 1) AS luong_thuc_linh;

-- E. Chot luong thu (dung BEGIN ... ROLLBACK de khong luu that)
-- BEGIN;
-- SELECT fn_chot_bang_luong(1, 2026) AS so_dong_da_ghi;
-- SELECT * FROM bang_luong WHERE thang = 1 AND nam = 2026;
-- ROLLBACK;

-- F. Doi chieu: so dong sai lech trong bang_luong (ky vong = 0)
-- SELECT COUNT(*) AS so_dong_sai_lech
-- FROM bang_luong
-- WHERE luong_thuc_linh <>
--       GREATEST(0, tong_thu_nhap - bao_hiem - thue_tncn - khau_tru_khac)
--    OR tong_thu_nhap <> luong_co_ban + tien_tang_ca + tong_phu_cap;
