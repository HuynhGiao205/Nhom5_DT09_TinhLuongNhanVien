-- TÁC GIẢ: NGUYỄN NHẬT ÁNH HỒNG - TV2
-- FILE: 02_data.sql

-- 1. MUC DICH
-- Tao du lieu mau phuc vu kiem thu he thong quan ly tinh luong.
-- Du lieu duoc tao dua tren cau truc bang trong 01_schema.sql
-- do TV1 thuc hien.
--
-- 2. SO LUONG DU LIEU
-- Du lieu danh muc: 22 dong, gom:
--   - ngach_bac: 6 dong
--   - tham_so_luong: 6 dong
--   - phu_cap: 5 dong
--   - bieu_thue: 5 dong
--
-- Du lieu giao dich/nghiep vu: 270 dong, gom:
--   - nhan_vien: 30 dong
--   - cham_cong: 180 dong
--   - nhan_vien_phu_cap: 30 dong
--   - bang_luong: 30 dong
--
-- 3. RANG BUOC DU LIEU
-- - Dam bao khoa chinh khong bi trung lap.
-- - Dam bao khoa ngoai tham chieu den ban ghi ton tai.
-- - Dam bao cac gia tri thoa man rang buoc CHECK.
-- - Su dung ON CONFLICT DO NOTHING de han che chen trung
--   khi chay lai script.
--
-- 4. CACH THUC HIEN
-- - Chay file 01_schema.sql cua TV1 truoc.
-- - Chon database nhom5_dt09.
-- - Sau do chay file 02_data.sql nay.
-- - Chay cac cau SELECT o phan C de kiem tra du lieu.
--
-- 5. LUU Y
-- - Du lieu la du lieu gia lap, chi phuc vu hoc tap.
-- - Cac muc luong, phu cap, bao hiem va thue la gia tri
--   mo phong, khong phai cong thuc tinh luong phap ly.
-- - ON CONFLICT DO NOTHING khong cap nhat du lieu cu
--   neu khoa duy nhat da ton tai.
-- ============================================================
BEGIN;

-- ============================================================
-- A. DU LIEU DANH MUC: 22 DONG
-- ============================================================

-- A1. NGACH_BAC: 6 DONG
-- Tao 6 ngach/bac mau.
-- Moi ngach co ma ngach, ten ngach, bac va he so luong.
-- Du lieu nay duoc bang NHAN_VIEN tham chieu thong qua
-- cot id_ngach_bac.
INSERT INTO ngach_bac
    (ma_ngach, ten_ngach, bac, he_so_luong, mo_ta)
VALUES
    ('NG01', 'Nhan vien ho tro', 1, 1.800, 'Du lieu mau'),
    ('NG02', 'Nhan vien nghiep vu', 2, 2.100, 'Du lieu mau'),
    ('NG03', 'Chuyen vien', 3, 2.500, 'Du lieu mau'),
    ('NG04', 'Chuyen vien chinh', 4, 3.000, 'Du lieu mau'),
    ('NG05', 'To truong', 5, 3.500, 'Du lieu mau'),
    ('NG06', 'Quan ly', 6, 4.000, 'Du lieu mau')
ON CONFLICT (ma_ngach, bac) DO NOTHING;

-- A2. THAM_SO_LUONG: 6 DONG
-- Tao 6 tham so phuc vu mo phong tinh luong.
-- Bao gom luong co so, he so tang ca, gio lam chuan,
-- ty le bao hiem va cac muc giam tru.
-- Moi tham so co ngay bat dau hieu luc.
INSERT INTO tham_so_luong
    (ma_tham_so, ten_tham_so, gia_tri, don_vi, ngay_hieu_luc, mo_ta)
VALUES
    ('LUONG_CO_SO', 'Luong co so mo phong', 2340000, 'VND/thang', DATE '2026-01-01', 'Gia tri gia lap'),
    ('HE_SO_TANG_CA', 'He so tang ca', 1.5, 'lan', DATE '2026-01-01', 'Gia tri gia lap'),
    ('SO_GIO_CHUAN', 'So gio lam viec chuan', 8, 'gio/ngay', DATE '2026-01-01', 'Gia tri gia lap'),
    ('TY_LE_BH_NV', 'Ty le bao hiem nhan vien', 10.5, '%', DATE '2026-01-01', 'Gia tri gia lap'),
    ('GIAM_TRU_BAN_THAN', 'Giam tru ban than mo phong', 11000000, 'VND/thang', DATE '2026-01-01', 'Gia tri gia lap'),
    ('GIAM_TRU_NGUOI_PHU_THUOC', 'Giam tru nguoi phu thuoc mo phong', 4400000, 'VND/thang', DATE '2026-01-01', 'Gia tri gia lap')
ON CONFLICT (ma_tham_so, ngay_hieu_luc) DO NOTHING;

-- A3. PHU_CAP: 5 DONG
-- Tao 5 loai phu cap.
-- CO_DINH: gia tri phu cap la mot so tien cu the.
-- PHAN_TRAM: gia tri phu cap duoc tinh theo phan tram.
-- Cac loai phu cap nay se duoc gan cho nhan vien
-- trong bang NHAN_VIEN_PHU_CAP.
INSERT INTO phu_cap
    (ma_phu_cap, ten_phu_cap, loai_tinh, gia_tri, mo_ta)
VALUES
    ('PC_AN_TRUA', 'Phu cap an trua', 'CO_DINH', 730000, 'Muc gia lap'),
    ('PC_DI_LAI', 'Phu cap di lai', 'CO_DINH', 500000, 'Muc gia lap'),
    ('PC_DIEN_THOAI', 'Phu cap dien thoai', 'CO_DINH', 300000, 'Muc gia lap'),
    ('PC_TRACH_NHIEM', 'Phu cap trach nhiem', 'PHAN_TRAM', 10, 'Ty le gia lap 10 phan tram'),
    ('PC_CHUYEN_CAN', 'Phu cap chuyen can', 'CO_DINH', 400000, 'Muc gia lap')
ON CONFLICT (ma_phu_cap) DO NOTHING;

-- A4. BIEU_THUE: 5 DONG
-- Tao 5 bac thue thu nhap ca nhan mo phong.
-- Moi bac co nguong thu nhap va thue suat rieng.
-- Bac cuoi cung co nguong_tren = NULL,
-- nghia la khong gioi han nguong thu nhap tren.
INSERT INTO bieu_thue
    (ma_bieu_thue, bac_thue, nguong_duoi, nguong_tren,
     thue_suat, ngay_hieu_luc, mo_ta)
VALUES
    ('TNCN_MAU_2026', 1, 0, 5000000, 5, DATE '2026-01-01', 'Bieu thue gia lap'),
    ('TNCN_MAU_2026', 2, 5000000, 10000000, 10, DATE '2026-01-01', 'Bieu thue gia lap'),
    ('TNCN_MAU_2026', 3, 10000000, 18000000, 15, DATE '2026-01-01', 'Bieu thue gia lap'),
    ('TNCN_MAU_2026', 4, 18000000, 32000000, 20, DATE '2026-01-01', 'Bieu thue gia lap'),
    ('TNCN_MAU_2026', 5, 32000000, NULL, 25, DATE '2026-01-01', 'Bieu thue gia lap')
ON CONFLICT (ma_bieu_thue, bac_thue, ngay_hieu_luc) DO NOTHING;

-- TONG DANH MUC: 6 + 6 + 5 + 5 = 22 DONG.


-- ============================================================
-- B. DU LIEU GIAO DICH / NGHIEP VU: 270 DONG
-- ============================================================

-- B1. NHAN_VIEN: 30 DONG
-- Tao 30 nhan vien mau.
-- Moi nhan vien co ma nhan vien rieng, thong tin ca nhan,
-- ngay vao lam, trang thai va ngach/bac.
-- Cot id_ngach_bac duoc lay tu bang NGACH_BAC,
-- dam bao khoa ngoai tham chieu den ngach/bac ton tai.
INSERT INTO nhan_vien
    (ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, email,
     so_dien_thoai, dia_chi, ngay_vao_lam, id_ngach_bac, trang_thai)
SELECT
    v.ma,
    v.ho_ten,
    (DATE '1985-01-01' + (v.stt * 120))::date,
    v.gioi_tinh,
    LOWER(v.ma) || '@example.com',
    '09' || LPAD((10000000 + v.stt * 137531)::text, 8, '0'),
    CASE (v.stt % 5)
        WHEN 0 THEN 'Da Nang'
        WHEN 1 THEN 'Ha Noi'
        WHEN 2 THEN 'Ho Chi Minh City'
        WHEN 3 THEN 'Quang Nam'
        ELSE 'Hue'
    END,
    (DATE '2018-01-01' + (v.stt * 90))::date,
    nb.id_ngach_bac,
    'DANG_LAM'
FROM (
    VALUES
        (1, 'NV001', 'Nguyen Minh Anh', 'NAM'),
        (2, 'NV002', 'Tran Quoc Bao', 'NAM'),
        (3, 'NV003', 'Le Thu Ha', 'NU'),
        (4, 'NV004', 'Pham Gia Huy', 'NAM'),
        (5, 'NV005', 'Hoang Ngoc Lan', 'NU'),
        (6, 'NV006', 'Vo Thanh Nam', 'NAM'),
        (7, 'NV007', 'Dang Phuong Linh', 'NU'),
        (8, 'NV008', 'Bui Duc Long', 'NAM'),
        (9, 'NV009', 'Do Khanh Vy', 'NU'),
        (10, 'NV010', 'Ngo Tuan Kiet', 'NAM'),
        (11, 'NV011', 'Duong Mai Chi', 'NU'),
        (12, 'NV012', 'Ly Hoang Phuc', 'NAM'),
        (13, 'NV013', 'Truong Bao Ngoc', 'NU'),
        (14, 'NV014', 'Phan Minh Quan', 'NAM'),
        (15, 'NV015', 'Mai Thuy Dung', 'NU'),
        (16, 'NV016', 'Cao Anh Khoa', 'NAM'),
        (17, 'NV017', 'Huynh Yen Nhi', 'NU'),
        (18, 'NV018', 'Lam Quoc Thinh', 'NAM'),
        (19, 'NV019', 'Ta Ngoc Tram', 'NU'),
        (20, 'NV020', 'Vu Duc Anh', 'NAM'),
        (21, 'NV021', 'Nguyen Ha My', 'NU'),
        (22, 'NV022', 'Tran Minh Tri', 'NAM'),
        (23, 'NV023', 'Le Bao Chau', 'NU'),
        (24, 'NV024', 'Pham Thanh Tung', 'NAM'),
        (25, 'NV025', 'Hoang Kim Ngan', 'NU'),
        (26, 'NV026', 'Vo Minh Duc', 'NAM'),
        (27, 'NV027', 'Dang Thu Trang', 'NU'),
        (28, 'NV028', 'Bui Gia Bao', 'NAM'),
        (29, 'NV029', 'Do Phuong Thao', 'NU'),
        (30, 'NV030', 'Ngo Hoai An', 'KHAC')
) AS v(stt, ma, ho_ten, gioi_tinh)
JOIN ngach_bac nb
  ON nb.ma_ngach = 'NG' || LPAD((((v.stt - 1) % 6) + 1)::text, 2, '0')
 AND nb.bac = ((v.stt - 1) % 6) + 1
ON CONFLICT (ma_nhan_vien) DO NOTHING;


-- B2. CHAM_CONG: 180 DONG
-- Tao du lieu cham cong cho 30 nhan vien trong 6 thang
-- dau nam 2026.
-- Moi nhan vien co 6 ban ghi cham cong.
-- Tong so ban ghi du kien: 30 x 6 = 180 dong.
-- Moi ban ghi gom thang, nam, ngay cong, ngay nghi
-- va so gio tang ca.
INSERT INTO cham_cong
    (ma_nhan_vien, thang, nam, so_ngay_cong,
     so_ngay_nghi, gio_tang_ca, ghi_chu)
SELECT
    nv.ma_nhan_vien,
    th.thang,
    2026,
    20 + (nv.stt % 3),
    1 + (nv.stt % 2),
    4 + (nv.stt % 12),
    'Cham cong mo phong'
FROM (
    SELECT ma_nhan_vien,
           ROW_NUMBER() OVER (ORDER BY ma_nhan_vien)::integer AS stt
    FROM nhan_vien
    WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
) AS nv
CROSS JOIN generate_series(1, 6) AS th(thang)
ON CONFLICT (ma_nhan_vien, thang, nam) DO NOTHING;


-- B3. NHAN_VIEN_PHU_CAP: 30 DONG
-- Gan phu cap cho tung nhan vien.
-- Moi nhan vien duoc gan mot loai phu cap mau.
-- Gia tri ap dung duoc lay theo loai phu cap:
-- CO_DINH la so tien cu the;
-- PHAN_TRAM la ty le phan tram tren luong co ban.
-- Tong so ban ghi du kien: 30 dong.
INSERT INTO nhan_vien_phu_cap
    (ma_nhan_vien, id_phu_cap, ngay_bat_dau, ngay_ket_thuc,
     gia_tri_ap_dung, ghi_chu)
SELECT
    nv.ma_nhan_vien,
    pc.id_phu_cap,
    DATE '2026-01-01',
    NULL,
    CASE pc.ma_phu_cap
        WHEN 'PC_AN_TRUA' THEN 730000
        WHEN 'PC_DI_LAI' THEN 500000
        WHEN 'PC_DIEN_THOAI' THEN 300000
        WHEN 'PC_TRACH_NHIEM' THEN 10
        ELSE 400000
    END,
    'Phu cap mo phong'
FROM (
    SELECT ma_nhan_vien,
           ROW_NUMBER() OVER (ORDER BY ma_nhan_vien)::integer AS stt
    FROM nhan_vien
    WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
) AS nv
JOIN phu_cap pc
  ON pc.ma_phu_cap = CASE ((nv.stt - 1) % 5)
       WHEN 0 THEN 'PC_AN_TRUA'
       WHEN 1 THEN 'PC_DI_LAI'
       WHEN 2 THEN 'PC_DIEN_THOAI'
       WHEN 3 THEN 'PC_TRACH_NHIEM'
       ELSE 'PC_CHUYEN_CAN'
     END
ON CONFLICT (ma_nhan_vien, id_phu_cap, ngay_bat_dau) DO NOTHING;



-- B4. BANG_LUONG: 30 DONG
-- Tao bang luong thang 06/2026 cho 30 nhan vien.
--
-- Du lieu tinh luong duoc lay tu cac bang:
-- - NHAN_VIEN: thong tin nhan vien.
-- - NGACH_BAC: he so luong.
-- - CHAM_CONG: so gio tang ca trong thang 06/2026.
-- - NHAN_VIEN_PHU_CAP: phu cap duoc gan cho nhan vien.
-- - PHU_CAP: loai tinh va gia tri phu cap.
--
-- Cac khoan tien duoc tinh mo phong:
-- - Luong co ban = Luong co so x He so luong.
-- - Tien tang ca = Luong co ban / 208 x 1.5 x Gio tang ca.
-- - Phu cap duoc tinh theo loai CO_DINH hoac PHAN_TRAM.
-- - Tong thu nhap = Luong co ban + Tien tang ca
--   + Tong phu cap.
-- - Bao hiem mo phong = 10.5% luong co ban.
-- - Thu nhap tinh thue = Tong thu nhap - Bao hiem
--   - Giam tru ban than, khong nho hon 0.
-- - Thue TNCN va khau tru khac tam de 0 trong bo du lieu.
-- - Luong thuc linh = Tong thu nhap - Bao hiem.
--
-- Luu y: Day la cong thuc mo phong de tao du lieu mau,
-- khong phai cong thuc tinh luong va thue chinh thuc.

WITH du_lieu AS (
    SELECT
        nv.ma_nhan_vien,

        -- Luong co ban
        2340000 * nb.he_so_luong AS luong_co_ban,

        -- So gio tang ca thuc te trong thang 06/2026
        COALESCE(cc.gio_tang_ca, 0) AS gio_tang_ca,

        -- Tong phu cap cua nhan vien
        COALESCE(pc.tong_phu_cap, 0) AS tong_phu_cap

    FROM nhan_vien nv

    JOIN ngach_bac nb
        ON nb.id_ngach_bac = nv.id_ngach_bac

    LEFT JOIN cham_cong cc
        ON cc.ma_nhan_vien = nv.ma_nhan_vien
       AND cc.thang = 6
       AND cc.nam = 2026

    LEFT JOIN LATERAL (
        SELECT
            SUM(
                CASE
                    WHEN p.loai_tinh = 'CO_DINH'
                        THEN COALESCE(nvp.gia_tri_ap_dung, p.gia_tri)

                    WHEN p.loai_tinh = 'PHAN_TRAM'
                        THEN (2340000 * nb.he_so_luong)
                             * COALESCE(nvp.gia_tri_ap_dung, p.gia_tri) / 100

                    ELSE 0
                END
            ) AS tong_phu_cap

        FROM nhan_vien_phu_cap nvp

        JOIN phu_cap p
            ON p.id_phu_cap = nvp.id_phu_cap

        WHERE nvp.ma_nhan_vien = nv.ma_nhan_vien
          AND nvp.ngay_bat_dau <= DATE '2026-06-30'
          AND (
              nvp.ngay_ket_thuc IS NULL
              OR nvp.ngay_ket_thuc >= DATE '2026-06-01'
          )
          AND p.trang_thai = TRUE
    ) pc ON TRUE

    WHERE nv.ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
),

tinh_luong AS (
    SELECT
        ma_nhan_vien,
        ROUND(luong_co_ban, 2) AS luong_co_ban,

        ROUND(
            (luong_co_ban / 208) * 1.5 * gio_tang_ca,
            2
        ) AS tien_tang_ca,

        ROUND(tong_phu_cap, 2) AS tong_phu_cap

    FROM du_lieu
)

INSERT INTO bang_luong
    (ma_nhan_vien, thang, nam, luong_co_ban, tien_tang_ca,
     tong_phu_cap, tong_thu_nhap, bao_hiem, thu_nhap_tinh_thue,
     thue_tncn, khau_tru_khac, luong_thuc_linh, trang_thai, ghi_chu)

SELECT
    ma_nhan_vien,
    6,
    2026,
    luong_co_ban,
    tien_tang_ca,
    tong_phu_cap,

    -- Tong thu nhap
    ROUND(luong_co_ban + tien_tang_ca + tong_phu_cap, 2),

    -- Bao hiem mo phong 10.5% luong co ban
    ROUND(luong_co_ban * 0.105, 2),

    -- Thu nhap tinh thue mo phong
    GREATEST(
        0,
        ROUND(
            luong_co_ban + tien_tang_ca + tong_phu_cap
            - (luong_co_ban * 0.105)
            - 11000000,
            2
        )
    ),

    -- Thue TNCN tam de 0 trong bo du lieu mau
    0,

    -- Khau tru khac
    0,

    -- Luong thuc linh
    GREATEST(
        0,
        ROUND(
            luong_co_ban + tien_tang_ca + tong_phu_cap
            - (luong_co_ban * 0.105),
            2
        )
    ),

    'NHAP',
    'Bang luong mo phong thang 06/2026'

FROM tinh_luong

ON CONFLICT (ma_nhan_vien, thang, nam)
DO UPDATE SET
    luong_co_ban = EXCLUDED.luong_co_ban,
    tien_tang_ca = EXCLUDED.tien_tang_ca,
    tong_phu_cap = EXCLUDED.tong_phu_cap,
    tong_thu_nhap = EXCLUDED.tong_thu_nhap,
    bao_hiem = EXCLUDED.bao_hiem,
    thu_nhap_tinh_thue = EXCLUDED.thu_nhap_tinh_thue,
    thue_tncn = EXCLUDED.thue_tncn,
    khau_tru_khac = EXCLUDED.khau_tru_khac,
    luong_thuc_linh = EXCLUDED.luong_thuc_linh,
    trang_thai = EXCLUDED.trang_thai,
    ghi_chu = EXCLUDED.ghi_chu;

COMMIT;


-- ============================================================
-- C. KIEM TRA DU LIEU SAU KHI NHAP
-- ============================================================
-- C. KIEM TRA DU LIEU SAU KHI NHAP
--
-- Muc dich:
-- 1. Dem so ban ghi trong tung bang.
-- 2. Kiem tra nhan vien da co du cham cong hay chua.
-- 3. Kiem tra lien ket khoa ngoai nhan vien - ngach bac.
-- 4. Kiem tra cac khoan tien trong bang luong co bi am
--    hay khong.
--
-- Ket qua mong doi:
-- - So luong ban ghi dat theo ke hoach.
-- - Cac truy van kiem tra loi khong tra ve dong nao.
-- ============================================================
-- ============================================================

-- C1. DEM SO DONG TRONG CAC BANG
SELECT 'ngach_bac' AS ten_bang, COUNT(*) AS so_dong
FROM ngach_bac
WHERE ma_ngach BETWEEN 'NG01' AND 'NG06'

UNION ALL
SELECT 'tham_so_luong', COUNT(*)
FROM tham_so_luong
WHERE ma_tham_so IN (
    'LUONG_CO_SO', 'HE_SO_TANG_CA', 'SO_GIO_CHUAN',
    'TY_LE_BH_NV', 'GIAM_TRU_BAN_THAN',
    'GIAM_TRU_NGUOI_PHU_THUOC'
)

UNION ALL
SELECT 'phu_cap', COUNT(*)
FROM phu_cap
WHERE ma_phu_cap IN (
    'PC_AN_TRUA', 'PC_DI_LAI', 'PC_DIEN_THOAI',
    'PC_TRACH_NHIEM', 'PC_CHUYEN_CAN'
)

UNION ALL
SELECT 'bieu_thue', COUNT(*)
FROM bieu_thue
WHERE ma_bieu_thue = 'TNCN_MAU_2026'

UNION ALL
SELECT 'nhan_vien', COUNT(*)
FROM nhan_vien
WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'

UNION ALL
SELECT 'cham_cong', COUNT(*)
FROM cham_cong
WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND nam = 2026
  AND thang BETWEEN 1 AND 6

UNION ALL
SELECT 'nhan_vien_phu_cap', COUNT(*)
FROM nhan_vien_phu_cap
WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'

UNION ALL
SELECT 'bang_luong', COUNT(*)
FROM bang_luong
WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND thang = 6
  AND nam = 2026

ORDER BY ten_bang;


-- C2. KIEM TRA NHAN VIEN CHUA CO CHAM CONG
-- Ket qua mong doi: khong co dong nao.
SELECT nv.ma_nhan_vien, nv.ho_ten
FROM nhan_vien nv
WHERE nv.ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND NOT EXISTS (
      SELECT 1
      FROM cham_cong cc
      WHERE cc.ma_nhan_vien = nv.ma_nhan_vien
        AND cc.nam = 2026
        AND cc.thang BETWEEN 1 AND 6
  );


-- C3. KIEM TRA KHOA NGOAI NHAN VIEN - NGACH BAC
-- Ket qua mong doi: khong co dong nao.
SELECT nv.ma_nhan_vien
FROM nhan_vien nv
LEFT JOIN ngach_bac nb
    ON nb.id_ngach_bac = nv.id_ngach_bac
WHERE nv.ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND nb.id_ngach_bac IS NULL;


-- C4. KIEM TRA CAC GIA TRI TIEN AM TRONG BANG LUONG
-- Ket qua mong doi: khong co dong nao.
SELECT ma_nhan_vien, thang, nam
FROM bang_luong
WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND (
      luong_co_ban < 0
      OR tien_tang_ca < 0
      OR tong_phu_cap < 0
      OR tong_thu_nhap < 0
      OR bao_hiem < 0
      OR thu_nhap_tinh_thue < 0
      OR thue_tncn < 0
      OR khau_tru_khac < 0
      OR luong_thuc_linh < 0
  );


-- ============================================================
-- D. XEM CHI TIET DU LIEU 8 BANG
-- Muc dich: Xem tung ban ghi va doi chieu thong tin
-- Luu y: Chi SELECT, khong thay doi du lieu
-- ============================================================


-- D1. XEM CHI TIET BANG NGACH BAC
SELECT *
FROM ngach_bac
WHERE ma_ngach BETWEEN 'NG01' AND 'NG06'
ORDER BY ma_ngach, bac;

-- NOTE KET QUA MONG DOI:
-- Hien thi 6 dong.
-- Kiem tra ma ngach, ten ngach, bac va he so luong.
-- He so luong mau: 1.8, 2.1, 2.5, 3.0, 3.5, 4.0.


-- D2. XEM CHI TIET BANG THAM SO LUONG
SELECT *
FROM tham_so_luong
WHERE ma_tham_so IN (
    'LUONG_CO_SO',
    'HE_SO_TANG_CA',
    'SO_GIO_CHUAN',
    'TY_LE_BH_NV',
    'GIAM_TRU_BAN_THAN',
    'GIAM_TRU_NGUOI_PHU_THUOC'
)
ORDER BY ma_tham_so;

-- NOTE KET QUA MONG DOI:
-- Hien thi 6 dong.
-- Kiem tra ten tham so, gia tri, don vi,
-- ngay hieu luc va mo ta.


-- D3. XEM CHI TIET BANG PHU CAP
SELECT *
FROM phu_cap
WHERE ma_phu_cap IN (
    'PC_AN_TRUA',
    'PC_DI_LAI',
    'PC_DIEN_THOAI',
    'PC_TRACH_NHIEM',
    'PC_CHUYEN_CAN'
)
ORDER BY ma_phu_cap;

-- NOTE KET QUA MONG DOI:
-- Hien thi 5 dong.
-- Kiem tra ma phu cap, ten phu cap,
-- loai tinh, gia tri va trang thai.


-- D4. XEM CHI TIET BANG BIEU THUE
SELECT *
FROM bieu_thue
WHERE ma_bieu_thue = 'TNCN_MAU_2026'
ORDER BY bac_thue;

-- NOTE KET QUA MONG DOI:
-- Hien thi 5 dong.
-- Kiem tra bac thue, nguong duoi,
-- nguong tren va thue suat.
-- Bac thue thu 5 co nguong tren la NULL.


-- D5. XEM CHI TIET NHAN VIEN KET HOP NGACH BAC
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    nv.ngay_sinh,
    nv.gioi_tinh,
    nv.email,
    nv.so_dien_thoai,
    nv.dia_chi,
    nv.ngay_vao_lam,
    nv.trang_thai,
    nb.ma_ngach,
    nb.ten_ngach,
    nb.bac,
    nb.he_so_luong
FROM nhan_vien nv
JOIN ngach_bac nb
    ON nv.id_ngach_bac = nb.id_ngach_bac
WHERE nv.ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
ORDER BY nv.ma_nhan_vien;

-- NOTE KET QUA MONG DOI:
-- Hien thi 30 nhan vien.
-- Moi nhan vien co thong tin ngach bac tuong ung.
-- Dung de xem chi tiet thong tin nhan vien va ngach bac.


-- D6. XEM CHI TIET BANG CHAM CONG
SELECT *
FROM cham_cong
WHERE ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND nam = 2026
  AND thang BETWEEN 1 AND 6
ORDER BY ma_nhan_vien, thang;

-- NOTE KET QUA MONG DOI:
-- Hien thi 180 dong.
-- Moi nhan vien co 6 dong cham cong.
-- Kiem tra thang, nam, so ngay cong,
-- so ngay nghi va gio tang ca.


-- D7. XEM CHI TIET NHAN VIEN VA PHU CAP
SELECT
    nvp.ma_nhan_vien,
    nv.ho_ten,
    pc.ma_phu_cap,
    pc.ten_phu_cap,
    pc.loai_tinh,
    pc.gia_tri,
    nvp.gia_tri_ap_dung,
    nvp.ngay_bat_dau,
    nvp.ngay_ket_thuc,
    nvp.ghi_chu
FROM nhan_vien_phu_cap nvp
JOIN nhan_vien nv
    ON nv.ma_nhan_vien = nvp.ma_nhan_vien
JOIN phu_cap pc
    ON pc.id_phu_cap = nvp.id_phu_cap
WHERE nvp.ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
ORDER BY nvp.ma_nhan_vien;

-- NOTE KET QUA MONG DOI:
-- Hien thi 30 dong.
-- Moi nhan vien co mot loai phu cap mau.
-- Kiem tra gia tri ap dung va thong tin phu cap.


-- D8. XEM CHI TIET BANG LUONG
SELECT
    bl.ma_nhan_vien,
    nv.ho_ten,
    bl.thang,
    bl.nam,
    bl.luong_co_ban,
    bl.tien_tang_ca,
    bl.tong_phu_cap,
    bl.tong_thu_nhap,
    bl.bao_hiem,
    bl.thu_nhap_tinh_thue,
    bl.thue_tncn,
    bl.khau_tru_khac,
    bl.luong_thuc_linh,
    bl.trang_thai,
    bl.ghi_chu
FROM bang_luong bl
JOIN nhan_vien nv
    ON nv.ma_nhan_vien = bl.ma_nhan_vien
WHERE bl.ma_nhan_vien BETWEEN 'NV001' AND 'NV030'
  AND bl.thang = 6
  AND bl.nam = 2026
ORDER BY bl.ma_nhan_vien;

-- NOTE KET QUA MONG DOI:
-- Hien thi 30 dong bang luong.
-- Moi nhan vien co mot bang luong thang 06/2026.
-- Kiem tra cac khoan luong, phu cap, bao hiem,
-- thu nhap tinh thue va luong thuc linh.

-- D9. TONG HOP KET QUA BANG LUONG THANG 06/2026
-- Muc dich:
-- Tong hop cac chi tieu luong cua 30 nhan vien.
-- Dung de doi chieu va trinh bay trong bao cao.

SELECT
    COUNT(*) AS so_nhan_vien,

    SUM(luong_co_ban) AS tong_luong_co_ban,

    SUM(tien_tang_ca) AS tong_tien_tang_ca,

    SUM(tong_phu_cap) AS tong_phu_cap,

    SUM(tong_thu_nhap) AS tong_thu_nhap,

    SUM(bao_hiem) AS tong_bao_hiem,

    SUM(thue_tncn) AS tong_thue_tncn,

    SUM(luong_thuc_linh) AS tong_thu_nhap_thuc_nhan,

    MIN(luong_thuc_linh) AS thuc_nhan_thap_nhat,

    MAX(luong_thuc_linh) AS thuc_nhan_cao_nhat,

    ROUND(AVG(luong_thuc_linh), 2) AS thuc_nhan_trung_binh

FROM bang_luong

WHERE thang = 6
  AND nam = 2026
  AND ma_nhan_vien BETWEEN 'NV001' AND 'NV030';


-- ============================================================
-- E. HUONG DAN DOI CHIEU KET QUA
-- ============================================================
-- 1. Muon xem so luong ban ghi:
--    Chay truy van C1.
--
-- 2. Muon xem thong tin chi tiet tung bang:
--    Chay D1 den D9.
--
-- 3. Muon kiem tra nhan vien thieu cham cong:
--    Chay C2. Ket qua mong doi: 0 dong.
--
-- 4. Muon kiem tra lien ket nhan vien - ngach bac:
--    Chay C3. Ket qua mong doi: 0 dong.
--
-- 5. Muon kiem tra cac khoan tien am:
--    Chay C4. Ket qua mong doi: 0 dong.
--
-- KET LUAN:
-- C1-C4 dung de kiem tra dieu kien du lieu.
-- D1-D9 dung de xem va doi chieu du lieu chi tiet.
-- ============================================================


