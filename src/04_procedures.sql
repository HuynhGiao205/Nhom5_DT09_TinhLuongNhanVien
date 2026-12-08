-- ============================================================
-- DE TAI DT09: QUAN LY TINH LUONG NHAN VIEN
-- FILE: src/tv4-procedures/04_procedures.sql
-- TAC GIA: Hoang Nguyen Quynh Nhu (TV4 - STORED PROCEDURES)
-- HE QTCSDL: POSTGRESQL 18
-- ============================================================

-- Luu y:
-- Chay file 01_schema.sql truoc khi chay file nay tren database nhom5_dt09.
-- Su dung CREATE OR REPLACE PROCEDURE de dam bao chay lai nhieu lan khong loi.

-- ============================================================
-- 1. THU TUC QUAN LY NHAN VIEN: THEM MOI HOAC CAP NHAT NHAN VIEN
-- Dap ung: IN, OUT, tham so DEFAULT, bien cuc bo, IF, RAISE EXCEPTION, EXCEPTION
-- ============================================================
CREATE OR REPLACE PROCEDURE sp_them_nhan_vien(
    IN p_ma_nhan_vien VARCHAR(20),
    IN p_ho_ten VARCHAR(150),
    IN p_ngay_vao_lam DATE,
    IN p_id_ngach_bac BIGINT,
    OUT p_thong_bao TEXT,
    IN p_ngay_sinh DATE DEFAULT NULL,
    IN p_gioi_tinh VARCHAR(20) DEFAULT 'KHAC',
    IN p_email VARCHAR(150) DEFAULT NULL,
    IN p_so_dien_thoai VARCHAR(20) DEFAULT NULL,
    IN p_dia_chi TEXT DEFAULT NULL,
    IN p_trang_thai VARCHAR(20) DEFAULT 'DANG_LAM'
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_dem_ngach_bac INT := 0;
    v_ton_tai_nv INT := 0;
BEGIN
    -- Kiem tra du lieu dau vao bat buoc
    IF p_ma_nhan_vien IS NULL OR BTRIM(p_ma_nhan_vien) = '' THEN
        RAISE EXCEPTION 'Ma nhan vien khong duoc de trong!';
    END IF;

    IF p_ho_ten IS NULL OR BTRIM(p_ho_ten) = '' THEN
        RAISE EXCEPTION 'Ho ten nhan vien khong duoc de trong!';
    END IF;

    IF p_ngay_sinh IS NOT NULL AND p_ngay_sinh >= p_ngay_vao_lam THEN
        RAISE EXCEPTION 'Ngay sinh (%) phai nho hon ngay vao lam (%)!', p_ngay_sinh, p_ngay_vao_lam;
    END IF;

    IF p_trang_thai NOT IN ('DANG_LAM', 'TAM_NGHI', 'DA_NGHI') THEN
        RAISE EXCEPTION 'Trang thai nhan vien (%) khong hop le!', p_trang_thai;
    END IF;

    -- Kiem tra id_ngach_bac co ton tai trong bang ngach_bac khong
    SELECT COUNT(*) INTO v_dem_ngach_bac
    FROM ngach_bac
    WHERE id_ngach_bac = p_id_ngach_bac;

    IF v_dem_ngach_bac = 0 THEN
        RAISE EXCEPTION 'Id ngach bac (%) khong ton tai trong he thong!', p_id_ngach_bac;
    END IF;

    -- Kiem tra nhan vien da ton tai chua de quyet dinh INSERT hay UPDATE
    SELECT COUNT(*) INTO v_ton_tai_nv
    FROM nhan_vien
    WHERE ma_nhan_vien = BTRIM(p_ma_nhan_vien);

    IF v_ton_tai_nv = 0 THEN
        INSERT INTO nhan_vien (
            ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, email,
            so_dien_thoai, dia_chi, ngay_vao_lam, id_ngach_bac, trang_thai
        ) VALUES (
            BTRIM(p_ma_nhan_vien), BTRIM(p_ho_ten), p_ngay_sinh, p_gioi_tinh, p_email,
            p_so_dien_thoai, p_dia_chi, p_ngay_vao_lam, p_id_ngach_bac, p_trang_thai
        );
        p_thong_bao := FORMAT('Them moi thanh cong nhan vien: %s - %s', p_ma_nhan_vien, p_ho_ten);
    ELSE
        UPDATE nhan_vien
        SET ho_ten = BTRIM(p_ho_ten),
            ngay_sinh = COALESCE(p_ngay_sinh, ngay_sinh),
            gioi_tinh = COALESCE(p_gioi_tinh, gioi_tinh),
            email = COALESCE(p_email, email),
            so_dien_thoai = COALESCE(p_so_dien_thoai, so_dien_thoai),
            dia_chi = COALESCE(p_dia_chi, dia_chi),
            ngay_vao_lam = p_ngay_vao_lam,
            id_ngach_bac = p_id_ngach_bac,
            trang_thai = p_trang_thai,
            ngay_cap_nhat = CURRENT_TIMESTAMP
        WHERE ma_nhan_vien = BTRIM(p_ma_nhan_vien);
        p_thong_bao := FORMAT('Cap nhat thanh cong thong tin nhan vien: %s', p_ma_nhan_vien);
    END IF;

EXCEPTION
    WHEN unique_violation THEN
        p_thong_bao := FORMAT('LOI TRUNG DU LIEU: Email (%) hoac ma nhan vien da ton tai!', p_email);
        RAISE EXCEPTION '%', p_thong_bao;
    WHEN check_violation THEN
        p_thong_bao := 'LOI RANG BUOC DU LIEU: Kiem tra lai dinh dang email, gioi tinh hoac ngay thang!';
        RAISE EXCEPTION '%', p_thong_bao;
    WHEN OTHERS THEN
        p_thong_bao := FORMAT('LOI HE THONG khi xu ly nhan vien %s: %s', p_ma_nhan_vien, SQLERRM);
        RAISE;
END;
$$;


-- ============================================================
-- 2. THU TUC CHAM CONG: GHI NHAN / CAP NHAT CHAM CONG THANG
-- Dap ung: IN, INOUT, tham so DEFAULT, bien cuc bo, IF, RAISE EXCEPTION, EXCEPTION
-- ============================================================
CREATE OR REPLACE PROCEDURE sp_cap_nhat_cham_cong(
    IN p_ma_nhan_vien VARCHAR(20),
    IN p_thang SMALLINT,
    IN p_nam SMALLINT,
    IN p_so_ngay_cong NUMERIC(5,2),
    IN p_so_ngay_nghi NUMERIC(5,2) DEFAULT 0,
    IN p_gio_tang_ca NUMERIC(7,2) DEFAULT 0,
    IN p_ghi_chu TEXT DEFAULT NULL,
    INOUT p_id_cham_cong BIGINT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_trang_thai_nv VARCHAR(20);
BEGIN
    -- Kiem tra thang, nam hop le
    IF p_thang NOT BETWEEN 1 AND 12 THEN
        RAISE EXCEPTION 'Thang cham cong (%) phai nam trong khoang 1 den 12!', p_thang;
    END IF;

    IF p_nam NOT BETWEEN 2000 AND 2100 THEN
        RAISE EXCEPTION 'Nam cham cong (%) khong hop le!', p_nam;
    END IF;

    -- Kiem tra gia tri ngay cong, ngay nghi, gio tang ca
    IF p_so_ngay_cong < 0 OR p_so_ngay_nghi < 0 OR p_gio_tang_ca < 0 THEN
        RAISE EXCEPTION 'So ngay cong, ngay nghi va gio tang ca khong duoc am!';
    END IF;

    IF (p_so_ngay_cong + p_so_ngay_nghi) > 31 THEN
        RAISE EXCEPTION 'Tong so ngay cong (%) va ngay nghi (%) khong duoc vuot qua 31 ngay!',
            p_so_ngay_cong, p_so_ngay_nghi;
    END IF;

    -- Kiem tra su ton tai va trang thai lam viec cua nhan vien
    SELECT trang_thai INTO v_trang_thai_nv
    FROM nhan_vien
    WHERE ma_nhan_vien = BTRIM(p_ma_nhan_vien);

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Khong tim thay nhan vien co ma: %', p_ma_nhan_vien;
    END IF;

    IF v_trang_thai_nv = 'DA_NGHI' THEN
        RAISE EXCEPTION 'Nhan vien % da nghi viec, khong the cham cong!', p_ma_nhan_vien;
    END IF;

    -- Kiem tra da co ban ghi cham cong cua nhan vien trong thang/nam nay chua
    SELECT id_cham_cong INTO p_id_cham_cong
    FROM cham_cong
    WHERE ma_nhan_vien = BTRIM(p_ma_nhan_vien)
      AND thang = p_thang
      AND nam = p_nam;

    IF p_id_cham_cong IS NULL THEN
        INSERT INTO cham_cong (
            ma_nhan_vien, thang, nam, so_ngay_cong, so_ngay_nghi, gio_tang_ca, ghi_chu
        ) VALUES (
            BTRIM(p_ma_nhan_vien), p_thang, p_nam, p_so_ngay_cong, p_so_ngay_nghi, p_gio_tang_ca, p_ghi_chu
        )
        RETURNING id_cham_cong INTO p_id_cham_cong;
    ELSE
        UPDATE cham_cong
        SET so_ngay_cong = p_so_ngay_cong,
            so_ngay_nghi = p_so_ngay_nghi,
            gio_tang_ca = p_gio_tang_ca,
            ghi_chu = COALESCE(p_ghi_chu, ghi_chu),
            ngay_cap_nhat = CURRENT_TIMESTAMP
        WHERE id_cham_cong = p_id_cham_cong;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Loi cap nhat cham cong cho NV % (Thang %/%): %',
            p_ma_nhan_vien, p_thang, p_nam, SQLERRM;
END;
$$;


-- ============================================================
-- 3. THU TUC TINH LUONG HANG THANG
-- Su dung ham fn_tinh_luong cua TV5 de dong bo cong thuc
-- ============================================================

CREATE OR REPLACE PROCEDURE sp_tinh_luong_thang(
    IN p_thang SMALLINT,
    IN p_nam SMALLINT,
    OUT p_so_nv_da_tinh INT,
    OUT p_tong_quy_luong NUMERIC(18,2),
    IN p_ma_nhan_vien VARCHAR(20) DEFAULT NULL,
    IN p_khau_tru_khac NUMERIC(18,2) DEFAULT 0,
    IN p_so_nguoi_phu_thuoc INTEGER DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    rec_nv RECORD;
    rec_luong RECORD;
    v_trang_thai_bl VARCHAR(20);
    v_so_dong INT;
    v_co_nhan_vien BOOLEAN := FALSE;
BEGIN
    -- 1. Kiem tra tham so
    IF p_thang NOT BETWEEN 1 AND 12
       OR p_nam NOT BETWEEN 2000 AND 2100 THEN
        RAISE EXCEPTION
            'Thang (%) hoac nam (%) khong hop le!',
            p_thang, p_nam;
    END IF;

    IF p_khau_tru_khac IS NULL OR p_khau_tru_khac < 0 THEN
        RAISE EXCEPTION
            'Khoan khau tru khac khong duoc NULL hoac am!';
    END IF;

    IF p_so_nguoi_phu_thuoc IS NULL
       OR p_so_nguoi_phu_thuoc < 0 THEN
        RAISE EXCEPTION
            'So nguoi phu thuoc khong hop le!';
    END IF;

    -- Neu tinh tat ca nhan vien thi khong ap dung
    -- mot so nguoi phu thuoc chung cho toan bo nhan vien.
    IF p_ma_nhan_vien IS NULL
       AND p_so_nguoi_phu_thuoc > 0 THEN
        RAISE EXCEPTION
            'Chi nhap so nguoi phu thuoc khi tinh rieng mot nhan vien!';
    END IF;

    p_so_nv_da_tinh := 0;
    p_tong_quy_luong := 0;

    -- 2. Duyet nhan vien dang lam
    FOR rec_nv IN
        SELECT ma_nhan_vien, ho_ten
        FROM nhan_vien
        WHERE trang_thai = 'DANG_LAM'
          AND (
              p_ma_nhan_vien IS NULL
              OR ma_nhan_vien = BTRIM(p_ma_nhan_vien)
          )
        ORDER BY ma_nhan_vien
    LOOP
        v_co_nhan_vien := TRUE;

        -- 3. Kiem tra bang luong da duyet/thanh toan
        SELECT trang_thai
        INTO v_trang_thai_bl
        FROM bang_luong
        WHERE ma_nhan_vien = rec_nv.ma_nhan_vien
          AND thang = p_thang
          AND nam = p_nam;

        IF v_trang_thai_bl IN ('DA_DUYET', 'DA_THANH_TOAN') THEN
            RAISE NOTICE
                'Bo qua nhan vien % vi bang luong da o trang thai %',
                rec_nv.ma_nhan_vien, v_trang_thai_bl;

            CONTINUE;
        END IF;

        -- 4. Goi ham tinh luong cua TV5
        SELECT *
        INTO rec_luong
        FROM fn_tinh_luong(
            rec_nv.ma_nhan_vien,
            p_thang::INTEGER,
            p_nam::INTEGER,
            p_so_nguoi_phu_thuoc,
            p_khau_tru_khac
        );

        -- 5. Luu ket qua vao bang luong
        INSERT INTO bang_luong (
            ma_nhan_vien,
            thang,
            nam,
            luong_co_ban,
            tien_tang_ca,
            tong_phu_cap,
            tong_thu_nhap,
            bao_hiem,
            thu_nhap_tinh_thue,
            thue_tncn,
            khau_tru_khac,
            luong_thuc_linh,
            trang_thai,
            ngay_tinh_luong,
            ghi_chu
        )
        VALUES (
            rec_luong.ma_nhan_vien,
            p_thang,
            p_nam,
            rec_luong.luong_co_ban,
            rec_luong.tien_tang_ca,
            rec_luong.tong_phu_cap,
            rec_luong.tong_thu_nhap,
            rec_luong.bao_hiem,
            rec_luong.thu_nhap_tinh_thue,
            rec_luong.thue_tncn,
            rec_luong.khau_tru_khac,
            rec_luong.luong_thuc_linh,
            'NHAP',
            CURRENT_TIMESTAMP,
            FORMAT(
                'Tinh luong thang %s/%s bang fn_tinh_luong',
                p_thang, p_nam
            )
        )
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
            ngay_tinh_luong = CURRENT_TIMESTAMP,
            ghi_chu = EXCLUDED.ghi_chu
        WHERE bang_luong.trang_thai = 'NHAP';

        GET DIAGNOSTICS v_so_dong = ROW_COUNT;

        IF v_so_dong > 0 THEN
            p_so_nv_da_tinh := p_so_nv_da_tinh + 1;
            p_tong_quy_luong :=
                p_tong_quy_luong + rec_luong.luong_thuc_linh;
        END IF;
    END LOOP;

    -- 6. Kiem tra nhan vien can tinh
    IF NOT v_co_nhan_vien THEN
        RAISE EXCEPTION
            'Khong tim thay nhan vien DANG_LAM phu hop de tinh luong!';
    END IF;

    RAISE NOTICE
        'Da tinh luong cho % nhan vien. Tong quy luong: % VND',
        p_so_nv_da_tinh, p_tong_quy_luong;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION
            'Loi tinh luong thang %/%: %',
            p_thang, p_nam, SQLERRM;
END;
$$;

-- ============================================================
-- 4. THU TUC THAO TAC PHUC VU TINH LUONG: DUYET / THANH TOAN BANG LUONG
-- Dap ung: IN, OUT, DEFAULT, bien cuc bo, IF, RAISE EXCEPTION, EXCEPTION
-- ============================================================
CREATE OR REPLACE PROCEDURE sp_chot_trang_thai_bang_luong(
    IN p_thang SMALLINT,
    IN p_nam SMALLINT,
    IN p_trang_thai_moi VARCHAR(20),
    OUT p_so_ban_ghi_cap_nhat INT,
    IN p_ma_nhan_vien VARCHAR(20) DEFAULT NULL -- NULL: chot cho toan bo bang luong trong thang
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_trang_thai_hien_tai VARCHAR(20);
BEGIN
    IF p_trang_thai_moi NOT IN ('DA_DUYET', 'DA_THANH_TOAN') THEN
        RAISE EXCEPTION 'Trang thai dich (%) khong hop le! Chi chap nhan DA_DUYET hoac DA_THANH_TOAN.', p_trang_thai_moi;
    END IF;

    IF p_ma_nhan_vien IS NOT NULL THEN
        SELECT trang_thai INTO v_trang_thai_hien_tai
        FROM bang_luong
        WHERE ma_nhan_vien = BTRIM(p_ma_nhan_vien)
          AND thang = p_thang
          AND nam = p_nam;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Khong tim thay bang luong thang %/% cua nhan vien %!', p_thang, p_nam, p_ma_nhan_vien;
        END IF;

        IF p_trang_thai_moi = 'DA_DUYET' AND v_trang_thai_hien_tai <> 'NHAP' THEN
            RAISE EXCEPTION 'Chi co the duyet bang luong dang o trang thai NHAP (hien tai: %)!', v_trang_thai_hien_tai;
        END IF;

        IF p_trang_thai_moi = 'DA_THANH_TOAN' AND v_trang_thai_hien_tai <> 'DA_DUYET' THEN
            RAISE EXCEPTION 'Chi co the thanh toan bang luong da duoc duyet DA_DUYET (hien tai: %)!', v_trang_thai_hien_tai;
        END IF;

        UPDATE bang_luong
        SET trang_thai = p_trang_thai_moi,
            ghi_chu = COALESCE(ghi_chu, '') || FORMAT(' -> Chuyen sang %s luc %s', p_trang_thai_moi, CURRENT_TIMESTAMP)
        WHERE ma_nhan_vien = BTRIM(p_ma_nhan_vien)
          AND thang = p_thang
          AND nam = p_nam;

        GET DIAGNOSTICS p_so_ban_ghi_cap_nhat = ROW_COUNT;
    ELSE
        IF p_trang_thai_moi = 'DA_DUYET' THEN
            UPDATE bang_luong
            SET trang_thai = 'DA_DUYET'
            WHERE thang = p_thang AND nam = p_nam AND trang_thai = 'NHAP';
        ELSE
            UPDATE bang_luong
            SET trang_thai = 'DA_THANH_TOAN'
            WHERE thang = p_thang AND nam = p_nam AND trang_thai = 'DA_DUYET';
        END IF;

        GET DIAGNOSTICS p_so_ban_ghi_cap_nhat = ROW_COUNT;

        IF p_so_ban_ghi_cap_nhat = 0 THEN
            RAISE EXCEPTION 'Khong co bang luong nao du dieu kien chuyen sang trang thai % trong thang %/%!',
                p_trang_thai_moi, p_thang, p_nam;
        END IF;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Loi cap nhat trang thai bang luong: %', SQLERRM;
END;
$$;


-- ============================================================
-- 5. KHOI LENH KIEM THU (TEST CASES: HOP LE & KHONG HOP LE)
-- Boi den tung lenh ben duoi va bam nut Play (▷) de chay thu
-- ============================================================
/*
-- Buoc A: Chuan bi du lieu nen toi thieu de test (neu DB chua co du lieu tu TV2)
INSERT INTO ngach_bac (id_ngach_bac, ma_ngach, ten_ngach, bac, he_so_luong, mo_ta)
VALUES (1, 'CNTT', 'Ky su phan mem', 1, 2.340, 'Ngach ky su bac 1')
ON CONFLICT (id_ngach_bac) DO NOTHING;

-- TEST CASE 1 (HOP LE): Them nhan vien moi dung tham so DEFAULT va nhan ket qua OUT
CALL sp_them_nhan_vien(
    p_ma_nhan_vien => 'NV_TEST_01',
    p_ho_ten => 'Nguyen Van An',
    p_ngay_vao_lam => '2026-01-15',
    p_id_ngach_bac => 1,
    p_thong_bao => NULL,
    p_ngay_sinh => '2000-05-20',
    p_gioi_tinh => 'NAM',
    p_email => 'an.nv.test@company.vn'
);

-- TEST CASE 2 (KHONG HOP LE - Ky vong bao loi): Ngay sinh lon hon ngay vao lam
CALL sp_them_nhan_vien(
    p_ma_nhan_vien => 'NV_TEST_ERR',
    p_ho_ten => 'Tran Thi Loi',
    p_ngay_vao_lam => '2026-01-15',
    p_id_ngach_bac => 1,
    p_thong_bao => NULL,
    p_ngay_sinh => '2027-01-01'
);

-- TEST CASE 3 (HOP LE): Cham cong thang 11/2026 cho NV_TEST_01
CALL sp_cap_nhat_cham_cong('NV_TEST_01', 11::SMALLINT, 2026::SMALLINT, 25.0, 1.0, 8.5, 'Di lam day du');

-- TEST CASE 4 (KHONG HOP LE - Ky vong bao loi): Tong ngay cong + ngay nghi > 31
CALL sp_cap_nhat_cham_cong('NV_TEST_01', 11::SMALLINT, 2026::SMALLINT, 28.0, 5.0, 0);

-- TEST CASE 5 (HOP LE): Tinh luong thang 11/2026 cho NV_TEST_01
CALL sp_tinh_luong_thang(11::SMALLINT, 2026::SMALLINT, NULL, NULL, 'NV_TEST_01', 0);
SELECT * FROM bang_luong WHERE ma_nhan_vien = 'NV_TEST_01' AND thang = 11 AND nam = 2026;

-- TEST CASE 6 (KHONG HOP LE - Ky vong bao loi): Thanh toan khi chua duyet (dang o NHAP)
CALL sp_chot_trang_thai_bang_luong(11::SMALLINT, 2026::SMALLINT, 'DA_THANH_TOAN', NULL, 'NV_TEST_01');

-- TEST CASE 7 (HOP LE): Duyet bang luong (NHAP -> DA_DUYET)
CALL sp_chot_trang_thai_bang_luong(11::SMALLINT, 2026::SMALLINT, 'DA_DUYET', NULL, 'NV_TEST_01');
*/
