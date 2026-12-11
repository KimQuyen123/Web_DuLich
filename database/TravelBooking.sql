-- TRAVELBOOKING V4 | MySQL 5.7.44 | 20 bang | 37 trigger
-- Sao luu database va tam dung website truoc khi nang cap.
-- IF NOT EXISTS khong thay the ALTER TABLE khi doi cau truc.
-- Ket noi dung UTC; import bang MySQL Client ho tro DELIMITER.
-- Doi chuyen/so luong khach sau khi giu ghe: tao don moi.

SET NAMES utf8mb4;
SET SESSION time_zone = '+00:00';
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ZERO_DATE,NO_ZERO_IN_DATE,NO_ENGINE_SUBSTITUTION';

CREATE DATABASE IF NOT EXISTS web_dulich
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE web_dulich;

-- ============================================================
-- I. QUAN LY TAI KHOAN
-- ============================================================

CREATE TABLE IF NOT EXISTS TAIKHOAN (
    MaTaiKhoan INT AUTO_INCREMENT PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NULL,
    SoDienThoai VARCHAR(16) NULL,
    MatKhauHash VARCHAR(255) NULL,
    VaiTro ENUM('Admin','Customer') NOT NULL DEFAULT 'Customer',
    NgaySinh DATE NULL,
    GioiTinh VARCHAR(20) NULL,
    QuocTich VARCHAR(50) NULL,
    TrangThai ENUM('Active','Suspended') NOT NULL DEFAULT 'Active',
    NgayTao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    BaoDonMoi BOOLEAN NOT NULL DEFAULT TRUE,
    BaoThanhToan BOOLEAN NOT NULL DEFAULT TRUE,
    BaoHuyDon BOOLEAN NOT NULL DEFAULT FALSE,
    remember_token VARCHAR(100) NULL,
    UNIQUE KEY uq_tk_email (Email),
    UNIQUE KEY uq_tk_sdt (SoDienThoai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET @sql = IF(
    EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'TAIKHOAN'
          AND COLUMN_NAME = 'remember_token'
    ),
    'SELECT 1',
    'ALTER TABLE TAIKHOAN ADD COLUMN remember_token VARCHAR(100) NULL'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

CREATE TABLE IF NOT EXISTS DATLAIMATKHAU (
    MaYeuCau INT AUTO_INCREMENT PRIMARY KEY,
    MaTaiKhoan INT NOT NULL,
    KenhXacThuc ENUM('Email','SMS') NOT NULL,
    MaXacThucHash VARCHAR(255) NOT NULL,
    NgayTao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    HetHanLuc DATETIME NOT NULL,
    DaSuDungLuc DATETIME NULL,
    SoLanThu INT UNSIGNED NOT NULL DEFAULT 0,
    KEY ix_otp_tk_ngay (MaTaiKhoan, NgayTao),
    CONSTRAINT fk_otp_tk FOREIGN KEY (MaTaiKhoan)
        REFERENCES TAIKHOAN(MaTaiKhoan) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS LIENKETDANGNHAP (
    NhaCungCap ENUM('Google','Facebook','Apple') NOT NULL,
    MaNguoiDung VARCHAR(255) COLLATE utf8mb4_bin NOT NULL,
    MaTaiKhoan INT NOT NULL,
    PRIMARY KEY (NhaCungCap, MaNguoiDung),
    UNIQUE KEY uq_lk_tk_ncc (MaTaiKhoan, NhaCungCap),
    CONSTRAINT fk_lk_tk FOREIGN KEY (MaTaiKhoan)
        REFERENCES TAIKHOAN(MaTaiKhoan) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- II. QUAN LY VAN CHUYEN
-- ============================================================

CREATE TABLE IF NOT EXISTS DIAPHUONG (
    MaDiaPhuong INT AUTO_INCREMENT PRIMARY KEY,
    TenDiaPhuong VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS DIEMDONTRA (
    MaDiem INT AUTO_INCREMENT PRIMARY KEY,
    KyHieuDiem VARCHAR(20) NOT NULL,
    TenDiem VARCHAR(150) NOT NULL,
    MaDiaPhuong INT NOT NULL,
    DiaChi VARCHAR(255) NULL,
    LoaiPhuongTien ENUM('Bus','Flight','Train') NOT NULL,
    UNIQUE KEY uq_diem_loai_kyhieu (LoaiPhuongTien, KyHieuDiem),
    UNIQUE KEY uq_diem_loai (MaDiem, LoaiPhuongTien),
    KEY ix_diem_dp_loai (MaDiaPhuong, LoaiPhuongTien),
    CONSTRAINT fk_diem_dp FOREIGN KEY (MaDiaPhuong)
        REFERENCES DIAPHUONG(MaDiaPhuong) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS NHACUNGCAP (
    MaNhaCungCap INT AUTO_INCREMENT PRIMARY KEY,
    KyHieuNhaCungCap VARCHAR(20) NOT NULL UNIQUE,
    TenNhaCungCap VARCHAR(150) NOT NULL,
    SoDienThoai VARCHAR(16) NULL,
    MaDiaPhuong INT NULL,
    HoatDong BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_ncc_dp FOREIGN KEY (MaDiaPhuong)
        REFERENCES DIAPHUONG(MaDiaPhuong) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS DICHVUNHACUNGCAP (
    MaNhaCungCap INT NOT NULL,
    LoaiPhuongTien ENUM('Bus','Flight','Train') NOT NULL,
    ChinhSach TEXT NULL,
    PRIMARY KEY (MaNhaCungCap, LoaiPhuongTien),
    CONSTRAINT fk_dv_ncc FOREIGN KEY (MaNhaCungCap)
        REFERENCES NHACUNGCAP(MaNhaCungCap) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS TUYEN (
    MaTuyen INT AUTO_INCREMENT PRIMARY KEY,
    KyHieuTuyen VARCHAR(20) NOT NULL UNIQUE,
    TenTuyen VARCHAR(150) NOT NULL,
    MaNhaCungCap INT NOT NULL,
    LoaiPhuongTien ENUM('Bus','Flight','Train') NOT NULL,
    MaDiemDon INT NOT NULL,
    MaDiemTra INT NOT NULL,
    KhoangCachKm INT UNSIGNED NULL,
    ThoiGianDuKien INT UNSIGNED NULL,
    HoatDong BOOLEAN NOT NULL DEFAULT TRUE,
    GhiChu TEXT NULL,
    UNIQUE KEY uq_tuyen_dv_diem (MaNhaCungCap, LoaiPhuongTien, MaDiemDon, MaDiemTra),
    KEY ix_tuyen_don_tra (MaDiemDon, MaDiemTra),
    CONSTRAINT fk_tuyen_dv FOREIGN KEY (MaNhaCungCap, LoaiPhuongTien)
        REFERENCES DICHVUNHACUNGCAP(MaNhaCungCap, LoaiPhuongTien) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tuyen_don FOREIGN KEY (MaDiemDon, LoaiPhuongTien)
        REFERENCES DIEMDONTRA(MaDiem, LoaiPhuongTien) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tuyen_tra FOREIGN KEY (MaDiemTra, LoaiPhuongTien)
        REFERENCES DIEMDONTRA(MaDiem, LoaiPhuongTien) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS PHUONGTIEN (
    MaPhuongTien INT AUTO_INCREMENT PRIMARY KEY,
    KyHieuPhuongTien VARCHAR(30) NOT NULL,
    MaNhaCungCap INT NOT NULL,
    LoaiPhuongTien ENUM('Bus','Flight','Train') NOT NULL,
    KieuPhuongTien VARCHAR(100) NOT NULL,
    HoatDong BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE KEY uq_pt_ncc_kyhieu (MaNhaCungCap, KyHieuPhuongTien),
    CONSTRAINT fk_pt_dv FOREIGN KEY (MaNhaCungCap, LoaiPhuongTien)
        REFERENCES DICHVUNHACUNGCAP(MaNhaCungCap, LoaiPhuongTien) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS GHE (
    MaGhe INT AUTO_INCREMENT PRIMARY KEY,
    MaPhuongTien INT NOT NULL,
    KyHieuGhe VARCHAR(10) NOT NULL,
    LoaiGhe VARCHAR(30) NOT NULL,
    KhoangToa VARCHAR(20) NOT NULL DEFAULT '',
    SoHang SMALLINT UNSIGNED NULL,
    KyHieuCot VARCHAR(10) NULL,
    UNIQUE KEY uq_ghe_vitri (MaPhuongTien, KhoangToa, KyHieuGhe),
    CONSTRAINT fk_ghe_pt FOREIGN KEY (MaPhuongTien)
        REFERENCES PHUONGTIEN(MaPhuongTien) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS CHUYEN (
    MaChuyen INT AUTO_INCREMENT PRIMARY KEY,
    KyHieuChuyen VARCHAR(30) NOT NULL UNIQUE,
    MaTuyen INT NOT NULL,
    MaPhuongTien INT NOT NULL,
    ThoiGianKhoiHanh DATETIME NOT NULL,
    ThoiGianDen DATETIME NOT NULL,
    GiaVe BIGINT UNSIGNED NOT NULL,
    HanhLyXachTay DECIMAL(5,2) NULL,
    HanhLyKyGui DECIMAL(5,2) NULL,
    TrangThai ENUM('Scheduled','Departed','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    UNIQUE KEY uq_chuyen_pt_gio (MaPhuongTien, ThoiGianKhoiHanh),
    KEY ix_chuyen_tuyen_gio (MaTuyen, ThoiGianKhoiHanh),
    KEY ix_chuyen_pt_khoanggio (MaPhuongTien, ThoiGianKhoiHanh, ThoiGianDen),
    CONSTRAINT fk_chuyen_tuyen FOREIGN KEY (MaTuyen)
        REFERENCES TUYEN(MaTuyen) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_chuyen_pt FOREIGN KEY (MaPhuongTien)
        REFERENCES PHUONGTIEN(MaPhuongTien) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS GHETHEOCHUYEN (
    MaChuyen INT NOT NULL,
    MaGhe INT NOT NULL,
    PhuThu BIGINT UNSIGNED NOT NULL DEFAULT 0,
    MoBan BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (MaChuyen, MaGhe),
    CONSTRAINT fk_gtc_chuyen FOREIGN KEY (MaChuyen)
        REFERENCES CHUYEN(MaChuyen) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_gtc_ghe FOREIGN KEY (MaGhe)
        REFERENCES GHE(MaGhe) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- III. QUAN LY DAT VE
-- ============================================================

CREATE TABLE IF NOT EXISTS UUDAI (
    MaUuDai INT AUTO_INCREMENT PRIMARY KEY,
    MaApDung VARCHAR(30) NOT NULL UNIQUE,
    TenUuDai VARCHAR(150) NOT NULL,
    LoaiPhuongTien ENUM('Bus','Flight','Train') NULL,
    LoaiGiamGia ENUM('Percentage','FixedAmount') NOT NULL,
    GiaTriGiam DECIMAL(15,2) NOT NULL,
    GiamToiDa BIGINT UNSIGNED NULL,
    GiaTriDonToiThieu BIGINT UNSIGNED NOT NULL DEFAULT 0,
    GioiHanLuotDung INT UNSIGNED NULL,
    GioiHanMoiKhach INT UNSIGNED NULL,
    NgayBatDau DATETIME NOT NULL,
    NgayKetThuc DATETIME NOT NULL,
    HoatDong BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS DONDATVE (
    MaDon INT AUTO_INCREMENT PRIMARY KEY,
    MaTraCuu VARCHAR(30) COLLATE utf8mb4_bin NOT NULL UNIQUE,
    MaTaiKhoan INT NULL,
    MaUuDai INT NULL,
    LoaiPhuongTien ENUM('Bus','Flight','Train') NOT NULL,
    KieuHanhTrinh ENUM('OneWay','RoundTrip') NOT NULL,
    TenLienHe VARCHAR(100) NOT NULL,
    EmailLienHe VARCHAR(150) NOT NULL,
    DienThoaiLienHe VARCHAR(16) NOT NULL,
    TienVe BIGINT NOT NULL,
    Thue BIGINT NOT NULL DEFAULT 0,
    PhiDichVu BIGINT NOT NULL DEFAULT 0,
    PhiBoSung BIGINT NOT NULL DEFAULT 0,
    TienGiam BIGINT NOT NULL DEFAULT 0,
    TongTien BIGINT GENERATED ALWAYS AS
        (TienVe + Thue + PhiDichVu + PhiBoSung - TienGiam) STORED,
    TrangThai ENUM('PendingConfirmation','Confirmed','Completed','Cancelled','Expired')
        NOT NULL DEFAULT 'PendingConfirmation',
    NgayDat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    NgayHuy DATETIME NULL,
    LyDoHuy VARCHAR(255) NULL,
    KEY ix_don_tk_ngay (MaTaiKhoan, NgayDat),
    KEY ix_don_email (EmailLienHe),
    KEY ix_don_tt_ngay (TrangThai, NgayDat),
    KEY ix_don_ud_tt_tk (MaUuDai, TrangThai, MaTaiKhoan),
    CONSTRAINT fk_don_tk FOREIGN KEY (MaTaiKhoan)
        REFERENCES TAIKHOAN(MaTaiKhoan) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_don_ud FOREIGN KEY (MaUuDai)
        REFERENCES UUDAI(MaUuDai) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS HANHTRINH (
    MaHanhTrinh INT AUTO_INCREMENT PRIMARY KEY,
    MaDon INT NOT NULL,
    MaChuyen INT NOT NULL,
    ChieuDi ENUM('Outbound','Return') NOT NULL,
    UNIQUE KEY uq_ht_don_chieu (MaDon, ChieuDi),
    UNIQUE KEY uq_ht_don_chuyen (MaDon, MaChuyen),
    UNIQUE KEY uq_ht_don_chuyen_ref (MaHanhTrinh, MaDon, MaChuyen),
    CONSTRAINT fk_ht_don FOREIGN KEY (MaDon)
        REFERENCES DONDATVE(MaDon) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_ht_chuyen FOREIGN KEY (MaChuyen)
        REFERENCES CHUYEN(MaChuyen) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS HANHKHACH (
    MaHanhKhach INT AUTO_INCREMENT PRIMARY KEY,
    MaDon INT NOT NULL,
    HoTen VARCHAR(100) NOT NULL,
    NgaySinh DATE NULL,
    LoaiHanhKhach ENUM('Adult','Child','Infant') NOT NULL DEFAULT 'Adult',
    QuocTich VARCHAR(50) NULL,
    LoaiGiayTo VARCHAR(30) NULL,
    GiayToMaHoa BLOB NULL,
    UNIQUE KEY uq_hk_don_ref (MaHanhKhach, MaDon),
    CONSTRAINT fk_hk_don FOREIGN KEY (MaDon)
        REFERENCES DONDATVE(MaDon) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS CHITIETDATVE (
    MaChiTiet INT AUTO_INCREMENT PRIMARY KEY,
    MaDon INT NOT NULL,
    MaHanhTrinh INT NOT NULL,
    MaHanhKhach INT NOT NULL,
    MaChuyen INT NOT NULL,
    MaGhe INT NOT NULL,
    GiaVeLucDat BIGINT UNSIGNED NOT NULL,
    PhuThuGhe BIGINT UNSIGNED NOT NULL DEFAULT 0,
    HanhLyMuaThem DECIMAL(5,2) NOT NULL DEFAULT 0,
    PhiHanhLy BIGINT UNSIGNED NOT NULL DEFAULT 0,
    HetHanGiuGhe DATETIME NULL,
    TrangThai ENUM('Held','Confirmed','Released') NOT NULL DEFAULT 'Held',
    ConHieuLuc TINYINT GENERATED ALWAYS AS
        (CASE WHEN TrangThai IN ('Held','Confirmed') THEN 1 ELSE NULL END) STORED,
    UNIQUE KEY uq_ct_ghe_hieuluc (MaChuyen, MaGhe, ConHieuLuc),
    UNIQUE KEY uq_ct_hk_hieuluc (MaHanhTrinh, MaHanhKhach, ConHieuLuc),
    KEY ix_ct_tt_hethan (TrangThai, HetHanGiuGhe),
    KEY ix_ct_don_tt (MaDon, TrangThai),
    CONSTRAINT fk_ct_ht FOREIGN KEY (MaHanhTrinh, MaDon, MaChuyen)
        REFERENCES HANHTRINH(MaHanhTrinh, MaDon, MaChuyen) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_ct_hk FOREIGN KEY (MaHanhKhach, MaDon)
        REFERENCES HANHKHACH(MaHanhKhach, MaDon) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_ct_gtc FOREIGN KEY (MaChuyen, MaGhe)
        REFERENCES GHETHEOCHUYEN(MaChuyen, MaGhe) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- IV. THANH TOAN, VE VA DANH GIA
-- ============================================================

CREATE TABLE IF NOT EXISTS THANHTOAN (
    MaThanhToan INT AUTO_INCREMENT PRIMARY KEY,
    MaDon INT NOT NULL,
    MaLanThu VARCHAR(100) COLLATE utf8mb4_bin NOT NULL UNIQUE,
    SoTien BIGINT UNSIGNED NOT NULL,
    PhuongThuc ENUM('Card','BankTransfer','EWallet') NOT NULL,
    CongThanhToan VARCHAR(50) NOT NULL,
    MaGiaoDich VARCHAR(100) COLLATE utf8mb4_bin NULL,
    TrangThai ENUM('Pending','Processing','Success','Failed','Expired','RefundPending','Refunded')
        NOT NULL DEFAULT 'Pending',
    NgayTao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    NgayThanhToan DATETIME NULL,
    NgayHoanTien DATETIME NULL,
    MaGiaoDichHoanTien VARCHAR(100) COLLATE utf8mb4_bin NULL,
    DaXacNhanDon BOOLEAN NOT NULL DEFAULT FALSE,
    DonDaThanhToan INT GENERATED ALWAYS AS
        (CASE WHEN DaXacNhanDon = 1 THEN MaDon ELSE NULL END) STORED,
    UNIQUE KEY uq_tt_giaodich (CongThanhToan, MaGiaoDich),
    UNIQUE KEY uq_tt_hoantien (CongThanhToan, MaGiaoDichHoanTien),
    UNIQUE KEY uq_tt_xacnhan (DonDaThanhToan),
    KEY ix_tt_tt_ngay (TrangThai, NgayThanhToan),
    CONSTRAINT fk_tt_don FOREIGN KEY (MaDon)
        REFERENCES DONDATVE(MaDon) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS VE (
    MaVe INT AUTO_INCREMENT PRIMARY KEY,
    MaChiTiet INT NOT NULL UNIQUE,
    KyHieuVe VARCHAR(30) COLLATE utf8mb4_bin NOT NULL UNIQUE,
    NgayPhatHanh DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    TrangThai ENUM('Issued','Invalid') NOT NULL DEFAULT 'Issued',
    CONSTRAINT fk_ve_ct FOREIGN KEY (MaChiTiet)
        REFERENCES CHITIETDATVE(MaChiTiet) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS DANHGIA (
    MaDanhGia INT AUTO_INCREMENT PRIMARY KEY,
    MaHanhTrinh INT NOT NULL UNIQUE,
    SoSao TINYINT UNSIGNED NOT NULL,
    NoiDung TEXT NULL,
    TrangThai ENUM('Pending','Published','Hidden') NOT NULL DEFAULT 'Pending',
    NgayDanhGia DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_dg_ht FOREIGN KEY (MaHanhTrinh)
        REFERENCES HANHTRINH(MaHanhTrinh) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- V. CAP NHAT TRIGGER VA PROCEDURE
-- ============================================================

DROP TRIGGER IF EXISTS trg_taikhoan_bi;
DROP TRIGGER IF EXISTS trg_taikhoan_bu;
DROP TRIGGER IF EXISTS trg_datlaimatkhau_bi;
DROP TRIGGER IF EXISTS trg_datlaimatkhau_bu;
DROP TRIGGER IF EXISTS trg_nhacungcap_bi;
DROP TRIGGER IF EXISTS trg_nhacungcap_bu;
DROP TRIGGER IF EXISTS trg_diemdontra_bu;
DROP TRIGGER IF EXISTS trg_tuyen_bi;
DROP TRIGGER IF EXISTS trg_tuyen_bu;
DROP TRIGGER IF EXISTS trg_phuongtien_bi;
DROP TRIGGER IF EXISTS trg_phuongtien_bu;
DROP TRIGGER IF EXISTS trg_ghe_bi;
DROP TRIGGER IF EXISTS trg_ghe_bu;
DROP TRIGGER IF EXISTS trg_chuyen_bi;
DROP TRIGGER IF EXISTS trg_chuyen_bu;
DROP TRIGGER IF EXISTS trg_ghetheochuyen_bi;
DROP TRIGGER IF EXISTS trg_ghetheochuyen_bu;
DROP TRIGGER IF EXISTS trg_uudai_bi;
DROP TRIGGER IF EXISTS trg_uudai_bu;
DROP TRIGGER IF EXISTS trg_dondatve_bi;
DROP TRIGGER IF EXISTS trg_dondatve_bu;
DROP TRIGGER IF EXISTS trg_hanhtrinh_bi;
DROP TRIGGER IF EXISTS trg_hanhtrinh_bu;
DROP TRIGGER IF EXISTS trg_hanhtrinh_bd;
DROP TRIGGER IF EXISTS trg_hanhkhach_bi;
DROP TRIGGER IF EXISTS trg_hanhkhach_bu;
DROP TRIGGER IF EXISTS trg_hanhkhach_bd;
DROP TRIGGER IF EXISTS trg_chitietdatve_bi;
DROP TRIGGER IF EXISTS trg_chitietdatve_bu;
DROP TRIGGER IF EXISTS trg_chitietdatve_bd;
DROP TRIGGER IF EXISTS trg_thanhtoan_bi;
DROP TRIGGER IF EXISTS trg_thanhtoan_bu;
DROP TRIGGER IF EXISTS trg_thanhtoan_bd;
DROP TRIGGER IF EXISTS trg_ve_bi;
DROP TRIGGER IF EXISTS trg_ve_bu;
DROP TRIGGER IF EXISTS trg_danhgia_bi;
DROP TRIGGER IF EXISTS trg_danhgia_bu;

DROP PROCEDURE IF EXISTS sp_kiemtra_taikhoan;
DROP PROCEDURE IF EXISTS sp_kiemtra_otp;
DROP PROCEDURE IF EXISTS sp_kiemtra_hoatdong;
DROP PROCEDURE IF EXISTS sp_kiemtra_tuyen;
DROP PROCEDURE IF EXISTS sp_kiemtra_ghe;
DROP PROCEDURE IF EXISTS sp_kiemtra_chuyen;
DROP PROCEDURE IF EXISTS sp_kiemtra_ghetheochuyen;
DROP PROCEDURE IF EXISTS sp_kiemtra_uudai;
DROP PROCEDURE IF EXISTS sp_kiemtra_dondatve;
DROP PROCEDURE IF EXISTS sp_kiemtra_sua_don;
DROP PROCEDURE IF EXISTS sp_kiemtra_cauhinh_don;
DROP PROCEDURE IF EXISTS sp_kiemtra_giayto;
DROP PROCEDURE IF EXISTS sp_kiemtra_don_thanhtoan;
DROP PROCEDURE IF EXISTS sp_kiemtra_thanhtoan;
DROP PROCEDURE IF EXISTS sp_kiemtra_sosao;

DELIMITER $$

-- ============================================================
-- VI. STORED PROCEDURE DUNG CHUNG
-- ============================================================

CREATE PROCEDURE sp_kiemtra_taikhoan(
    INOUT p_Email VARCHAR(150), INOUT p_SDT VARCHAR(16),
    IN p_BaoDonMoi TINYINT, IN p_BaoThanhToan TINYINT, IN p_BaoHuyDon TINYINT
)
BEGIN
    SET p_Email = NULLIF(LOWER(TRIM(p_Email)), '');
    SET p_SDT = NULLIF(TRIM(p_SDT), '');
    IF p_Email IS NULL AND p_SDT IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Can email hoac so dien thoai';
    END IF;
    IF p_SDT IS NOT NULL AND p_SDT NOT REGEXP '^[+]?[0-9]{8,15}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'So dien thoai khong hop le';
    END IF;
    IF p_BaoDonMoi NOT IN (0,1) OR p_BaoThanhToan NOT IN (0,1) OR p_BaoHuyDon NOT IN (0,1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gia tri thong bao khong hop le';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_otp(
    IN p_NgayTao DATETIME, IN p_HetHan DATETIME, IN p_DaSuDung DATETIME
)
BEGIN
    IF p_HetHan <= p_NgayTao OR
       (p_DaSuDung IS NOT NULL AND (p_DaSuDung < p_NgayTao OR p_DaSuDung > p_HetHan)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thoi gian OTP khong hop le';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_hoatdong(IN p_HoatDong TINYINT)
BEGIN
    IF p_HoatDong NOT IN (0,1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'HoatDong phai la 0 hoac 1';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_tuyen(
    IN p_DiemDon INT, IN p_DiemTra INT, IN p_KhoangCach INT UNSIGNED,
    IN p_ThoiGian INT UNSIGNED, IN p_HoatDong TINYINT
)
BEGIN
    CALL sp_kiemtra_hoatdong(p_HoatDong);
    IF p_DiemDon = p_DiemTra THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Diem don va diem tra phai khac nhau';
    END IF;
    IF p_KhoangCach = 0 OR p_ThoiGian = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khoang cach va thoi gian phai lon hon 0';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_ghe(IN p_SoHang SMALLINT UNSIGNED)
BEGIN
    IF p_SoHang = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'So hang phai lon hon 0';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_chuyen(
    IN p_MaChuyen INT, IN p_MaTuyen INT, IN p_MaPT INT,
    IN p_KhoiHanh DATETIME, IN p_ThoiGianDen DATETIME,
    IN p_XachTay DECIMAL(5,2), IN p_KyGui DECIMAL(5,2),
    IN p_TrangThai VARCHAR(20), IN p_KiemTraHoatDong BOOLEAN
)
BEGIN
    IF p_ThoiGianDen <= p_KhoiHanh THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thoi gian den phai sau khoi hanh';
    END IF;
    IF p_XachTay < 0 OR p_KyGui < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh ly khong duoc am';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM TUYEN t JOIN PHUONGTIEN p
          ON t.MaNhaCungCap = p.MaNhaCungCap AND t.LoaiPhuongTien = p.LoaiPhuongTien
        WHERE t.MaTuyen = p_MaTuyen AND p.MaPhuongTien = p_MaPT
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phuong tien khong phu hop voi tuyen';
    END IF;
    IF p_TrangThai = 'Scheduled' AND p_KiemTraHoatDong = 1 AND NOT EXISTS (
        SELECT 1 FROM TUYEN t
        JOIN PHUONGTIEN p ON p.MaPhuongTien = p_MaPT
        JOIN NHACUNGCAP n ON n.MaNhaCungCap = t.MaNhaCungCap
        WHERE t.MaTuyen = p_MaTuyen AND t.HoatDong = 1 AND p.HoatDong = 1 AND n.HoatDong = 1
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tuyen, phuong tien va nha cung cap phai hoat dong';
    END IF;
    IF p_TrangThai <> 'Cancelled' AND EXISTS (
        SELECT 1 FROM CHUYEN c
        WHERE c.MaPhuongTien = p_MaPT AND c.TrangThai <> 'Cancelled'
          AND (p_MaChuyen IS NULL OR c.MaChuyen <> p_MaChuyen)
          AND c.ThoiGianKhoiHanh < p_ThoiGianDen AND c.ThoiGianDen > p_KhoiHanh
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phuong tien da co chuyen trung thoi gian';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_ghetheochuyen(
    IN p_MaChuyen INT, IN p_MaGhe INT, IN p_MoBan TINYINT
)
BEGIN
    IF p_MoBan NOT IN (0,1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MoBan phai la 0 hoac 1';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM CHUYEN c JOIN GHE g ON c.MaPhuongTien = g.MaPhuongTien
        WHERE c.MaChuyen = p_MaChuyen AND g.MaGhe = p_MaGhe
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ghe khong thuoc phuong tien cua chuyen';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_uudai(
    IN p_HoatDong TINYINT, IN p_BatDau DATETIME, IN p_KetThuc DATETIME,
    IN p_Loai VARCHAR(20), IN p_GiaTri DECIMAL(15,2),
    IN p_GioiHan INT UNSIGNED, IN p_GioiHanKhach INT UNSIGNED
)
BEGIN
    CALL sp_kiemtra_hoatdong(p_HoatDong);
    IF p_KetThuc <= p_BatDau OR p_GiaTri <= 0
       OR (p_Loai = 'Percentage' AND p_GiaTri > 100)
       OR (p_Loai = 'FixedAmount' AND p_GiaTri <> FLOOR(p_GiaTri)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thoi gian hoac gia tri uu dai khong hop le';
    END IF;
    IF p_GioiHan = 0 OR p_GioiHanKhach = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gioi han luot dung phai lon hon 0';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_dondatve(
    IN p_TienVe BIGINT, IN p_Thue BIGINT, IN p_PhiDichVu BIGINT,
    IN p_PhiBoSung BIGINT, IN p_TienGiam BIGINT,
    INOUT p_Email VARCHAR(150), INOUT p_SDT VARCHAR(16)
)
BEGIN
    IF p_TienVe < 0 OR p_Thue < 0 OR p_PhiDichVu < 0 OR p_PhiBoSung < 0 OR p_TienGiam < 0
       OR p_TienGiam > p_TienVe + p_Thue + p_PhiDichVu + p_PhiBoSung THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cac khoan tien khong hop le';
    END IF;
    SET p_Email = LOWER(TRIM(p_Email));
    SET p_SDT = TRIM(p_SDT);
    IF p_SDT NOT REGEXP '^[+]?[0-9]{8,15}$' OR p_Email = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thong tin lien he khong hop le';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_sua_don(IN p_MaDon INT)
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM DONDATVE WHERE MaDon = p_MaDon AND TrangThai = 'PendingConfirmation'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don khong con cho phep thay doi';
    END IF;
    IF EXISTS (
        SELECT 1 FROM THANHTOAN WHERE MaDon = p_MaDon
        AND TrangThai IN ('Pending','Processing','Success','RefundPending','Refunded')
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don da bat dau thanh toan';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_cauhinh_don(IN p_MaDon INT)
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM HANHTRINH WHERE MaDon = p_MaDon AND ChieuDi = 'Outbound'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don chua co hanh trinh chieu di';
    END IF;
    IF EXISTS (
        SELECT 1 FROM DONDATVE WHERE MaDon = p_MaDon AND KieuHanhTrinh = 'RoundTrip'
    ) AND NOT EXISTS (
        SELECT 1 FROM HANHTRINH WHERE MaDon = p_MaDon AND ChieuDi = 'Return'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don khu hoi chua co chieu ve';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_giayto(IN p_Loai VARCHAR(30), IN p_GiayTo BLOB)
BEGIN
    IF (p_Loai IS NULL AND p_GiayTo IS NOT NULL)
       OR (p_Loai IS NOT NULL AND p_GiayTo IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thong tin giay to phai di cung nhau';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_don_thanhtoan(IN p_MaDon INT, IN p_SoTien BIGINT UNSIGNED)
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM DONDATVE WHERE MaDon = p_MaDon
          AND TrangThai = 'PendingConfirmation' AND TongTien = p_SoTien
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don khong du dieu kien thanh toan';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM HANHKHACH WHERE MaDon = p_MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don chua co hanh khach';
    END IF;
    CALL sp_kiemtra_cauhinh_don(p_MaDon);

    IF EXISTS (
        SELECT 1 FROM HANHKHACH hk JOIN HANHTRINH ht ON ht.MaDon = hk.MaDon
        WHERE hk.MaDon = p_MaDon AND NOT EXISTS (
            SELECT 1 FROM CHITIETDATVE ct JOIN CHUYEN c ON c.MaChuyen = ct.MaChuyen
            WHERE ct.MaHanhKhach = hk.MaHanhKhach AND ct.MaHanhTrinh = ht.MaHanhTrinh
              AND ct.TrangThai = 'Held' AND ct.HetHanGiuGhe > UTC_TIMESTAMP()
              AND c.TrangThai = 'Scheduled' AND c.ThoiGianKhoiHanh > UTC_TIMESTAMP()
        )
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh khach chua du ghe hop le de thanh toan';
    END IF;
    IF EXISTS (
        SELECT 1 FROM CHITIETDATVE WHERE MaDon = p_MaDon AND TrangThai = 'Held'
          AND (HetHanGiuGhe IS NULL OR HetHanGiuGhe <= UTC_TIMESTAMP())
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don co ghe da het han giu';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM DONDATVE d WHERE d.MaDon = p_MaDon
          AND d.TienVe = (
              SELECT COALESCE(SUM(GiaVeLucDat),0) FROM CHITIETDATVE
              WHERE MaDon = p_MaDon AND TrangThai = 'Held'
          )
          AND d.PhiBoSung = (
              SELECT COALESCE(SUM(PhuThuGhe + PhiHanhLy),0) FROM CHITIETDATVE
              WHERE MaDon = p_MaDon AND TrangThai = 'Held'
          )
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tong tien ve hoac phi bo sung khong khop';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_thanhtoan(
    IN p_TrangThai VARCHAR(20), IN p_DaXacNhan TINYINT,
    IN p_NgayTT DATETIME, IN p_NgayHoan DATETIME
)
BEGIN
    IF p_DaXacNhan NOT IN (0,1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'DaXacNhanDon phai la 0 hoac 1';
    END IF;
    IF p_TrangThai IN ('Success','RefundPending','Refunded') AND p_NgayTT IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thieu ngay thanh toan';
    END IF;
    IF p_TrangThai = 'Success' AND p_DaXacNhan <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Success phai dung de xac nhan don';
    END IF;
    IF p_TrangThai = 'Refunded' AND (p_NgayHoan IS NULL OR p_NgayHoan < p_NgayTT) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thoi diem hoan tien khong hop le';
    END IF;
END$$

CREATE PROCEDURE sp_kiemtra_sosao(IN p_SoSao TINYINT UNSIGNED)
BEGIN
    IF p_SoSao NOT BETWEEN 1 AND 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'So sao phai tu 1 den 5';
    END IF;
END$$

-- ============================================================
-- VII. TRIGGER
-- ============================================================

CREATE TRIGGER trg_taikhoan_bi BEFORE INSERT ON TAIKHOAN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_taikhoan(NEW.Email, NEW.SoDienThoai,
        NEW.BaoDonMoi, NEW.BaoThanhToan, NEW.BaoHuyDon);
END$$

CREATE TRIGGER trg_taikhoan_bu BEFORE UPDATE ON TAIKHOAN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_taikhoan(NEW.Email, NEW.SoDienThoai,
        NEW.BaoDonMoi, NEW.BaoThanhToan, NEW.BaoHuyDon);
END$$

CREATE TRIGGER trg_datlaimatkhau_bi BEFORE INSERT ON DATLAIMATKHAU FOR EACH ROW
BEGIN
    CALL sp_kiemtra_otp(NEW.NgayTao, NEW.HetHanLuc, NEW.DaSuDungLuc);
END$$

CREATE TRIGGER trg_datlaimatkhau_bu BEFORE UPDATE ON DATLAIMATKHAU FOR EACH ROW
BEGIN
    CALL sp_kiemtra_otp(NEW.NgayTao, NEW.HetHanLuc, NEW.DaSuDungLuc);
    IF OLD.DaSuDungLuc IS NOT NULL AND NOT (NEW.DaSuDungLuc <=> OLD.DaSuDungLuc) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OTP da su dung khong duoc khoi phuc';
    END IF;
    IF NEW.SoLanThu < OLD.SoLanThu THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong duoc giam so lan thu OTP';
    END IF;
END$$

CREATE TRIGGER trg_nhacungcap_bi BEFORE INSERT ON NHACUNGCAP FOR EACH ROW
    CALL sp_kiemtra_hoatdong(NEW.HoatDong)$$

CREATE TRIGGER trg_nhacungcap_bu BEFORE UPDATE ON NHACUNGCAP FOR EACH ROW
    CALL sp_kiemtra_hoatdong(NEW.HoatDong)$$

CREATE TRIGGER trg_diemdontra_bu BEFORE UPDATE ON DIEMDONTRA FOR EACH ROW
BEGIN
    IF (NEW.MaDiaPhuong <> OLD.MaDiaPhuong OR NEW.LoaiPhuongTien <> OLD.LoaiPhuongTien)
       AND EXISTS (
           SELECT 1 FROM TUYEN WHERE MaDiemDon = OLD.MaDiem OR MaDiemTra = OLD.MaDiem
       ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi dia phuong hoac loai cua diem da gan tuyen';
    END IF;
END$$

CREATE TRIGGER trg_tuyen_bi BEFORE INSERT ON TUYEN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_tuyen(NEW.MaDiemDon, NEW.MaDiemTra,
        NEW.KhoangCachKm, NEW.ThoiGianDuKien, NEW.HoatDong);
END$$

CREATE TRIGGER trg_tuyen_bu BEFORE UPDATE ON TUYEN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_tuyen(NEW.MaDiemDon, NEW.MaDiemTra,
        NEW.KhoangCachKm, NEW.ThoiGianDuKien, NEW.HoatDong);
    IF (NEW.MaNhaCungCap <> OLD.MaNhaCungCap OR NEW.LoaiPhuongTien <> OLD.LoaiPhuongTien
        OR NEW.MaDiemDon <> OLD.MaDiemDon OR NEW.MaDiemTra <> OLD.MaDiemTra)
       AND EXISTS (SELECT 1 FROM CHUYEN WHERE MaTuyen = OLD.MaTuyen) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi lo trinh cua tuyen da co chuyen';
    END IF;
END$$

CREATE TRIGGER trg_phuongtien_bi BEFORE INSERT ON PHUONGTIEN FOR EACH ROW
    CALL sp_kiemtra_hoatdong(NEW.HoatDong)$$

CREATE TRIGGER trg_phuongtien_bu BEFORE UPDATE ON PHUONGTIEN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_hoatdong(NEW.HoatDong);
    IF (NEW.MaNhaCungCap <> OLD.MaNhaCungCap OR NEW.LoaiPhuongTien <> OLD.LoaiPhuongTien)
       AND EXISTS (SELECT 1 FROM CHUYEN WHERE MaPhuongTien = OLD.MaPhuongTien) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi loai hoac nha cung cap khi da co chuyen';
    END IF;
END$$

CREATE TRIGGER trg_ghe_bi BEFORE INSERT ON GHE FOR EACH ROW
    CALL sp_kiemtra_ghe(NEW.SoHang)$$

CREATE TRIGGER trg_ghe_bu BEFORE UPDATE ON GHE FOR EACH ROW
BEGIN
    CALL sp_kiemtra_ghe(NEW.SoHang);
    IF NEW.MaPhuongTien <> OLD.MaPhuongTien
       AND EXISTS (SELECT 1 FROM GHETHEOCHUYEN WHERE MaGhe = OLD.MaGhe) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong chuyen ghe da duoc gan chuyen';
    END IF;
END$$

CREATE TRIGGER trg_chuyen_bi BEFORE INSERT ON CHUYEN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_chuyen(NULL, NEW.MaTuyen, NEW.MaPhuongTien,
        NEW.ThoiGianKhoiHanh, NEW.ThoiGianDen, NEW.HanhLyXachTay,
        NEW.HanhLyKyGui, NEW.TrangThai, TRUE);
END$$

CREATE TRIGGER trg_chuyen_bu BEFORE UPDATE ON CHUYEN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_chuyen(OLD.MaChuyen, NEW.MaTuyen, NEW.MaPhuongTien,
        NEW.ThoiGianKhoiHanh, NEW.ThoiGianDen, NEW.HanhLyXachTay,
        NEW.HanhLyKyGui, NEW.TrangThai,
        NEW.MaTuyen <> OLD.MaTuyen OR NEW.MaPhuongTien <> OLD.MaPhuongTien
        OR NEW.ThoiGianKhoiHanh <> OLD.ThoiGianKhoiHanh OR NEW.ThoiGianDen <> OLD.ThoiGianDen);

    IF (NEW.MaPhuongTien <> OLD.MaPhuongTien OR NEW.MaTuyen <> OLD.MaTuyen)
       AND EXISTS (SELECT 1 FROM GHETHEOCHUYEN WHERE MaChuyen = OLD.MaChuyen) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi tuyen hoac phuong tien khi da tao ghe';
    END IF;
    IF (NEW.MaPhuongTien <> OLD.MaPhuongTien OR NEW.MaTuyen <> OLD.MaTuyen
        OR NEW.ThoiGianKhoiHanh <> OLD.ThoiGianKhoiHanh OR NEW.ThoiGianDen <> OLD.ThoiGianDen)
       AND EXISTS (
           SELECT 1 FROM HANHTRINH h JOIN DONDATVE d ON d.MaDon = h.MaDon
           WHERE h.MaChuyen = OLD.MaChuyen
             AND d.TrangThai IN ('PendingConfirmation','Confirmed','Completed')
       ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong tu y doi lich chuyen da co don';
    END IF;
    IF NEW.TrangThai <> OLD.TrangThai AND NOT (
        (OLD.TrangThai = 'Scheduled' AND NEW.TrangThai IN ('Departed','Cancelled'))
        OR (OLD.TrangThai = 'Departed' AND NEW.TrangThai IN ('Completed','Cancelled'))
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chuyen trang thai chuyen khong hop le';
    END IF;
END$$

CREATE TRIGGER trg_ghetheochuyen_bi BEFORE INSERT ON GHETHEOCHUYEN FOR EACH ROW
    CALL sp_kiemtra_ghetheochuyen(NEW.MaChuyen, NEW.MaGhe, NEW.MoBan)$$

CREATE TRIGGER trg_ghetheochuyen_bu BEFORE UPDATE ON GHETHEOCHUYEN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_ghetheochuyen(NEW.MaChuyen, NEW.MaGhe, NEW.MoBan);
    IF NEW.MaChuyen <> OLD.MaChuyen OR NEW.MaGhe <> OLD.MaGhe THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi dinh danh ghe theo chuyen';
    END IF;
END$$

CREATE TRIGGER trg_uudai_bi BEFORE INSERT ON UUDAI FOR EACH ROW
BEGIN
    CALL sp_kiemtra_uudai(NEW.HoatDong, NEW.NgayBatDau, NEW.NgayKetThuc,
        NEW.LoaiGiamGia, NEW.GiaTriGiam, NEW.GioiHanLuotDung, NEW.GioiHanMoiKhach);
END$$

CREATE TRIGGER trg_uudai_bu BEFORE UPDATE ON UUDAI FOR EACH ROW
BEGIN
    CALL sp_kiemtra_uudai(NEW.HoatDong, NEW.NgayBatDau, NEW.NgayKetThuc,
        NEW.LoaiGiamGia, NEW.GiaTriGiam, NEW.GioiHanLuotDung, NEW.GioiHanMoiKhach);
END$$

CREATE TRIGGER trg_dondatve_bi BEFORE INSERT ON DONDATVE FOR EACH ROW
BEGIN
    CALL sp_kiemtra_dondatve(NEW.TienVe, NEW.Thue, NEW.PhiDichVu,
        NEW.PhiBoSung, NEW.TienGiam, NEW.EmailLienHe, NEW.DienThoaiLienHe);
    IF NEW.TrangThai <> 'PendingConfirmation' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don moi phai o trang thai cho xac nhan';
    END IF;
    IF NEW.NgayHuy IS NOT NULL OR NEW.LyDoHuy IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don moi khong duoc co thong tin huy';
    END IF;
END$$

CREATE TRIGGER trg_dondatve_bu BEFORE UPDATE ON DONDATVE FOR EACH ROW
BEGIN
    CALL sp_kiemtra_dondatve(NEW.TienVe, NEW.Thue, NEW.PhiDichVu,
        NEW.PhiBoSung, NEW.TienGiam, NEW.EmailLienHe, NEW.DienThoaiLienHe);

    IF NEW.TrangThai <> OLD.TrangThai AND NOT (
        (OLD.TrangThai = 'PendingConfirmation' AND NEW.TrangThai IN ('Confirmed','Cancelled','Expired'))
        OR (OLD.TrangThai = 'Confirmed' AND NEW.TrangThai IN ('Completed','Cancelled'))
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chuyen trang thai don khong hop le';
    END IF;

    IF (NEW.LoaiPhuongTien <> OLD.LoaiPhuongTien OR NEW.KieuHanhTrinh <> OLD.KieuHanhTrinh)
       AND EXISTS (SELECT 1 FROM HANHTRINH WHERE MaDon = OLD.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi loai hanh trinh khi da chon chuyen';
    END IF;

    IF (OLD.TrangThai <> 'PendingConfirmation' OR EXISTS (
        SELECT 1 FROM THANHTOAN WHERE MaDon = OLD.MaDon
          AND TrangThai IN ('Pending','Processing','Success','RefundPending','Refunded')
    )) AND (
        NEW.TienVe <> OLD.TienVe OR NEW.Thue <> OLD.Thue OR NEW.PhiDichVu <> OLD.PhiDichVu
        OR NEW.PhiBoSung <> OLD.PhiBoSung OR NEW.TienGiam <> OLD.TienGiam
        OR NOT (NEW.MaUuDai <=> OLD.MaUuDai) OR NOT (NEW.MaTaiKhoan <=> OLD.MaTaiKhoan)
        OR NEW.MaTraCuu <> OLD.MaTraCuu OR NEW.LoaiPhuongTien <> OLD.LoaiPhuongTien
        OR NEW.KieuHanhTrinh <> OLD.KieuHanhTrinh
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong sua thong tin don khi dang hoac da thanh toan';
    END IF;

    IF NEW.TrangThai = 'Confirmed' AND OLD.TrangThai <> 'Confirmed' THEN
        IF NOT EXISTS (
            SELECT 1 FROM THANHTOAN p WHERE p.MaDon = NEW.MaDon
              AND p.DaXacNhanDon = 1 AND p.TrangThai = 'Success'
              AND p.SoTien = NEW.TienVe + NEW.Thue + NEW.PhiDichVu + NEW.PhiBoSung - NEW.TienGiam
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don chua co thanh toan hop le';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM HANHKHACH WHERE MaDon = NEW.MaDon) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don chua co hanh khach';
        END IF;
        CALL sp_kiemtra_cauhinh_don(NEW.MaDon);

        IF EXISTS (
            SELECT 1 FROM HANHKHACH hk JOIN HANHTRINH ht ON hk.MaDon = ht.MaDon
            WHERE hk.MaDon = NEW.MaDon AND NOT EXISTS (
                SELECT 1 FROM CHITIETDATVE ct
                WHERE ct.MaHanhKhach = hk.MaHanhKhach AND ct.MaHanhTrinh = ht.MaHanhTrinh
                  AND ct.TrangThai = 'Confirmed'
            )
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh khach chua du ghe xac nhan';
        END IF;
        IF EXISTS (SELECT 1 FROM CHITIETDATVE WHERE MaDon = NEW.MaDon AND TrangThai = 'Held') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don van con ghe chua xac nhan';
        END IF;
        IF NEW.TienVe <> (
            SELECT COALESCE(SUM(GiaVeLucDat),0) FROM CHITIETDATVE
            WHERE MaDon = NEW.MaDon AND TrangThai = 'Confirmed'
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tong tien ve khong khop';
        END IF;
        IF NEW.PhiBoSung <> (
            SELECT COALESCE(SUM(PhuThuGhe + PhiHanhLy),0) FROM CHITIETDATVE
            WHERE MaDon = NEW.MaDon AND TrangThai = 'Confirmed'
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tong phi bo sung khong khop';
        END IF;
    END IF;

    IF NEW.TrangThai = 'Completed' AND OLD.TrangThai <> 'Completed' AND EXISTS (
        SELECT 1 FROM HANHTRINH h JOIN CHUYEN c ON h.MaChuyen = c.MaChuyen
        WHERE h.MaDon = NEW.MaDon AND c.TrangThai <> 'Completed'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh trinh chua hoan thanh';
    END IF;
    IF NEW.TrangThai = 'Cancelled' AND (NEW.NgayHuy IS NULL OR NEW.NgayHuy < NEW.NgayDat) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thoi gian huy don khong hop le';
    END IF;
END$$

CREATE TRIGGER trg_hanhtrinh_bi BEFORE INSERT ON HANHTRINH FOR EACH ROW
BEGIN
    CALL sp_kiemtra_sua_don(NEW.MaDon);
    IF EXISTS (SELECT 1 FROM CHITIETDATVE WHERE MaDon = NEW.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don da giu ghe, muon doi hanh trinh phai tao don moi';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM DONDATVE d
        JOIN CHUYEN c ON c.MaChuyen = NEW.MaChuyen JOIN TUYEN t ON t.MaTuyen = c.MaTuyen
        WHERE d.MaDon = NEW.MaDon AND d.LoaiPhuongTien = t.LoaiPhuongTien
          AND c.TrangThai = 'Scheduled' AND c.ThoiGianKhoiHanh > UTC_TIMESTAMP()
          AND (NEW.ChieuDi = 'Outbound' OR d.KieuHanhTrinh = 'RoundTrip')
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh trinh khong phu hop voi don';
    END IF;
    IF NEW.ChieuDi = 'Return' AND NOT EXISTS (
        SELECT 1 FROM HANHTRINH h
        JOIN CHUYEN c1 ON h.MaChuyen = c1.MaChuyen JOIN TUYEN t1 ON c1.MaTuyen = t1.MaTuyen
        JOIN CHUYEN c2 ON c2.MaChuyen = NEW.MaChuyen JOIN TUYEN t2 ON c2.MaTuyen = t2.MaTuyen
        WHERE h.MaDon = NEW.MaDon AND h.ChieuDi = 'Outbound'
          AND t1.MaDiemDon = t2.MaDiemTra AND t1.MaDiemTra = t2.MaDiemDon
          AND c2.ThoiGianKhoiHanh >= c1.ThoiGianDen
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chieu ve khong hop le';
    END IF;
END$$

CREATE TRIGGER trg_hanhtrinh_bu BEFORE UPDATE ON HANHTRINH FOR EACH ROW
BEGIN
    CALL sp_kiemtra_sua_don(OLD.MaDon);
    IF NEW.MaHanhTrinh <> OLD.MaHanhTrinh OR NEW.MaDon <> OLD.MaDon
       OR NEW.MaChuyen <> OLD.MaChuyen OR NEW.ChieuDi <> OLD.ChieuDi THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Muon doi chuyen hay tao lai hanh trinh hoac don moi';
    END IF;
END$$

CREATE TRIGGER trg_hanhtrinh_bd BEFORE DELETE ON HANHTRINH FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM CHITIETDATVE WHERE MaDon = OLD.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don da tung giu ghe, doi chuyen phai tao don moi';
    END IF;
    CALL sp_kiemtra_sua_don(OLD.MaDon);
    IF EXISTS (SELECT 1 FROM THANHTOAN WHERE MaDon = OLD.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong xoa hanh trinh cua don da thanh toan';
    END IF;
    IF OLD.ChieuDi = 'Outbound' AND EXISTS (
        SELECT 1 FROM HANHTRINH WHERE MaDon = OLD.MaDon AND ChieuDi = 'Return'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phai xoa chieu ve truoc';
    END IF;
END$$

CREATE TRIGGER trg_hanhkhach_bi BEFORE INSERT ON HANHKHACH FOR EACH ROW
BEGIN
    CALL sp_kiemtra_sua_don(NEW.MaDon);
    IF EXISTS (SELECT 1 FROM CHITIETDATVE WHERE MaDon = NEW.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don da giu ghe, muon them khach phai tao don moi';
    END IF;
    CALL sp_kiemtra_giayto(NEW.LoaiGiayTo, NEW.GiayToMaHoa);
END$$

CREATE TRIGGER trg_hanhkhach_bu BEFORE UPDATE ON HANHKHACH FOR EACH ROW
BEGIN
    IF NEW.MaHanhKhach <> OLD.MaHanhKhach OR NEW.MaDon <> OLD.MaDon THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi dinh danh hanh khach';
    END IF;
    CALL sp_kiemtra_sua_don(OLD.MaDon);
    CALL sp_kiemtra_giayto(NEW.LoaiGiayTo, NEW.GiayToMaHoa);
END$$

CREATE TRIGGER trg_hanhkhach_bd BEFORE DELETE ON HANHKHACH FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM CHITIETDATVE WHERE MaDon = OLD.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don da giu ghe, muon bot khach phai tao don moi';
    END IF;
    CALL sp_kiemtra_sua_don(OLD.MaDon);
    IF EXISTS (SELECT 1 FROM THANHTOAN WHERE MaDon = OLD.MaDon) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong xoa hanh khach cua don da thanh toan';
    END IF;
END$$

CREATE TRIGGER trg_chitietdatve_bi BEFORE INSERT ON CHITIETDATVE FOR EACH ROW
BEGIN
    DECLARE v_HienTai DATETIME;
    DECLARE v_KhoiHanh DATETIME;
    DECLARE v_HanGiuCu DATETIME;
    SET v_HienTai = UTC_TIMESTAMP();

    IF NEW.TrangThai <> 'Held' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chi tiet dat ve moi phai la Held';
    END IF;
    IF NEW.HanhLyMuaThem < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh ly khong duoc am';
    END IF;
    CALL sp_kiemtra_sua_don(NEW.MaDon);
    CALL sp_kiemtra_cauhinh_don(NEW.MaDon);

    IF NOT EXISTS (
        SELECT 1 FROM GHETHEOCHUYEN g JOIN CHUYEN c ON c.MaChuyen = g.MaChuyen
        JOIN DONDATVE d ON d.MaDon = NEW.MaDon
        WHERE g.MaChuyen = NEW.MaChuyen AND g.MaGhe = NEW.MaGhe AND g.MoBan = 1
          AND c.TrangThai = 'Scheduled' AND c.ThoiGianKhoiHanh > v_HienTai
          AND d.TrangThai = 'PendingConfirmation'
          AND NEW.GiaVeLucDat = c.GiaVe AND NEW.PhuThuGhe = g.PhuThu
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ghe, chuyen, don hoac gia ve khong hop le';
    END IF;

    SELECT ThoiGianKhoiHanh INTO v_KhoiHanh FROM CHUYEN WHERE MaChuyen = NEW.MaChuyen;
    SELECT MIN(HetHanGiuGhe) INTO v_HanGiuCu FROM CHITIETDATVE WHERE MaDon = NEW.MaDon;

    SET NEW.HetHanGiuGhe = LEAST(
        v_HienTai + INTERVAL 15 MINUTE, v_KhoiHanh,
        COALESCE(v_HanGiuCu, v_HienTai + INTERVAL 15 MINUTE)
    );
    IF NEW.HetHanGiuGhe IS NULL OR NEW.HetHanGiuGhe <= v_HienTai THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don da het han giu ghe, vui long tao don moi';
    END IF;
END$$

CREATE TRIGGER trg_chitietdatve_bu BEFORE UPDATE ON CHITIETDATVE FOR EACH ROW
BEGIN
    IF NEW.MaChiTiet <> OLD.MaChiTiet OR NEW.MaDon <> OLD.MaDon
       OR NEW.MaHanhTrinh <> OLD.MaHanhTrinh OR NEW.MaHanhKhach <> OLD.MaHanhKhach
       OR NEW.MaChuyen <> OLD.MaChuyen OR NEW.MaGhe <> OLD.MaGhe THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi dinh danh chi tiet dat ve';
    END IF;
    IF NEW.HanhLyMuaThem < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh ly khong duoc am';
    END IF;
    IF NOT (NEW.HetHanGiuGhe <=> OLD.HetHanGiuGhe) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong duoc thay doi han giu ghe';
    END IF;
    IF NEW.GiaVeLucDat <> OLD.GiaVeLucDat OR NEW.PhuThuGhe <> OLD.PhuThuGhe THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong sua gia ve va phu thu da giu';
    END IF;
    IF NEW.TrangThai <> OLD.TrangThai AND NOT (
        (OLD.TrangThai = 'Held' AND NEW.TrangThai IN ('Confirmed','Released'))
        OR (OLD.TrangThai = 'Confirmed' AND NEW.TrangThai = 'Released')
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chuyen trang thai ghe khong hop le';
    END IF;

    IF OLD.TrangThai = 'Held' AND NEW.TrangThai = 'Confirmed' THEN
        IF OLD.HetHanGiuGhe IS NULL OR OLD.HetHanGiuGhe <= UTC_TIMESTAMP() THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ghe da het han giu';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM THANHTOAN p JOIN DONDATVE d ON d.MaDon = p.MaDon
            JOIN CHUYEN c ON c.MaChuyen = NEW.MaChuyen
            WHERE p.MaDon = NEW.MaDon AND p.TrangThai = 'Success' AND p.DaXacNhanDon = 1
              AND p.SoTien = d.TongTien AND d.TrangThai = 'PendingConfirmation'
              AND c.TrangThai = 'Scheduled' AND c.ThoiGianKhoiHanh > UTC_TIMESTAMP()
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ghe chua du dieu kien xac nhan';
        END IF;
    END IF;

    IF OLD.TrangThai = 'Confirmed' AND NEW.TrangThai = 'Released' THEN
        IF NOT EXISTS (SELECT 1 FROM DONDATVE WHERE MaDon = NEW.MaDon AND TrangThai = 'Cancelled') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phai huy don truoc khi nha ghe da dat';
        END IF;
        IF EXISTS (SELECT 1 FROM VE WHERE MaChiTiet = OLD.MaChiTiet AND TrangThai = 'Issued') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phai vo hieu hoa ve truoc khi nha ghe';
        END IF;
    END IF;

    IF OLD.TrangThai = 'Held' AND NEW.TrangThai = 'Released' AND OLD.HetHanGiuGhe > UTC_TIMESTAMP()
       AND EXISTS (
           SELECT 1 FROM THANHTOAN WHERE MaDon = OLD.MaDon AND TrangThai IN ('Pending','Processing','Success')
       ) AND EXISTS (
           SELECT 1 FROM DONDATVE WHERE MaDon = OLD.MaDon AND TrangThai = 'PendingConfirmation'
       ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong nha ghe dang thanh toan khi chua het han';
    END IF;

    IF (OLD.TrangThai IN ('Confirmed','Released') OR NEW.TrangThai <> OLD.TrangThai
        OR OLD.HetHanGiuGhe <= UTC_TIMESTAMP() OR EXISTS (
            SELECT 1 FROM THANHTOAN WHERE MaDon = OLD.MaDon
              AND TrangThai IN ('Pending','Processing','Success','RefundPending','Refunded')
        ))
       AND (NEW.PhiHanhLy <> OLD.PhiHanhLy OR NEW.HanhLyMuaThem <> OLD.HanhLyMuaThem) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong sua hanh ly cua ghe da khoa';
    END IF;
END$$

CREATE TRIGGER trg_chitietdatve_bd BEFORE DELETE ON CHITIETDATVE FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong xoa lich su dat ghe, hay dung Released';
END$$

CREATE TRIGGER trg_thanhtoan_bi BEFORE INSERT ON THANHTOAN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_thanhtoan(NEW.TrangThai, NEW.DaXacNhanDon,
        NEW.NgayThanhToan, NEW.NgayHoanTien);

    IF NEW.DaXacNhanDon = 1 AND NEW.TrangThai <> 'Success' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Giao dich xac nhan don khong hop le';
    END IF;
    IF NEW.TrangThai IN ('Pending','Processing','Success') THEN
        CALL sp_kiemtra_don_thanhtoan(NEW.MaDon, NEW.SoTien);
        IF EXISTS (
            SELECT 1 FROM THANHTOAN WHERE MaDon = NEW.MaDon
              AND (TrangThai IN ('Pending','Processing','Success','RefundPending') OR DaXacNhanDon = 1)
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don dang co giao dich thanh toan';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_thanhtoan_bu BEFORE UPDATE ON THANHTOAN FOR EACH ROW
BEGIN
    CALL sp_kiemtra_thanhtoan(NEW.TrangThai, NEW.DaXacNhanDon,
        NEW.NgayThanhToan, NEW.NgayHoanTien);

    IF NEW.MaThanhToan <> OLD.MaThanhToan OR NEW.MaDon <> OLD.MaDon
       OR NEW.MaLanThu <> OLD.MaLanThu OR NEW.SoTien <> OLD.SoTien
       OR NEW.CongThanhToan <> OLD.CongThanhToan OR NEW.PhuongThuc <> OLD.PhuongThuc THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong thay doi thong tin giao dich';
    END IF;
    IF OLD.MaGiaoDich IS NOT NULL AND NOT (NEW.MaGiaoDich <=> OLD.MaGiaoDich) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi ma giao dich da cap';
    END IF;
    IF OLD.NgayThanhToan IS NOT NULL AND NOT (NEW.NgayThanhToan <=> OLD.NgayThanhToan) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi ngay thanh toan';
    END IF;

    IF NEW.TrangThai <> OLD.TrangThai AND NOT (
        (OLD.TrangThai = 'Pending' AND NEW.TrangThai IN ('Processing','Success','Failed','Expired','RefundPending'))
        OR (OLD.TrangThai = 'Processing' AND NEW.TrangThai IN ('Success','Failed','Expired','RefundPending'))
        OR (OLD.TrangThai IN ('Failed','Expired') AND NEW.TrangThai = 'RefundPending')
        OR (OLD.TrangThai = 'Success' AND NEW.TrangThai = 'RefundPending')
        OR (OLD.TrangThai = 'RefundPending' AND NEW.TrangThai = 'Refunded')
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chuyen trang thai thanh toan khong hop le';
    END IF;

    IF NEW.DaXacNhanDon = 1 AND (
        NEW.TrangThai NOT IN ('Success','RefundPending','Refunded') OR NOT EXISTS (
            SELECT 1 FROM DONDATVE WHERE MaDon = NEW.MaDon AND TongTien = NEW.SoTien
        )
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Giao dich xac nhan don khong hop le';
    END IF;

    IF OLD.DaXacNhanDon = 0 AND NEW.DaXacNhanDon = 1 THEN
        IF NEW.TrangThai <> 'Success' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Don khong con du dieu kien xac nhan';
        END IF;
        CALL sp_kiemtra_don_thanhtoan(NEW.MaDon, NEW.SoTien);
    END IF;

    IF OLD.DaXacNhanDon = 1 AND NEW.DaXacNhanDon <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong huy co xac nhan giao dich';
    END IF;
    IF OLD.TrangThai = 'Success' AND NEW.TrangThai = 'RefundPending' AND NOT EXISTS (
        SELECT 1 FROM DONDATVE WHERE MaDon = NEW.MaDon AND TrangThai IN ('Cancelled','Expired')
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phai huy don truoc khi hoan tien';
    END IF;
    IF OLD.TrangThai = 'Refunded' AND (
        NOT (NEW.NgayHoanTien <=> OLD.NgayHoanTien)
        OR NOT (NEW.MaGiaoDichHoanTien <=> OLD.MaGiaoDichHoanTien)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong sua giao dich da hoan tien';
    END IF;
END$$

CREATE TRIGGER trg_thanhtoan_bd BEFORE DELETE ON THANHTOAN FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong xoa lich su thanh toan';
END$$

CREATE TRIGGER trg_ve_bi BEFORE INSERT ON VE FOR EACH ROW
BEGIN
    IF NEW.TrangThai <> 'Issued' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ve moi phai o trang thai Issued';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM CHITIETDATVE ct JOIN DONDATVE d ON d.MaDon = ct.MaDon
        JOIN THANHTOAN p ON p.MaDon = d.MaDon
        WHERE ct.MaChiTiet = NEW.MaChiTiet AND ct.TrangThai = 'Confirmed'
          AND d.TrangThai IN ('Confirmed','Completed') AND p.DaXacNhanDon = 1
          AND p.TrangThai = 'Success' AND p.SoTien = d.TongTien
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chi phat hanh ve khi don va ghe da xac nhan';
    END IF;
END$$

CREATE TRIGGER trg_ve_bu BEFORE UPDATE ON VE FOR EACH ROW
BEGIN
    IF OLD.TrangThai = 'Invalid' AND NEW.TrangThai = 'Issued' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ve da huy khong duoc kich hoat lai';
    END IF;
    IF NEW.MaVe <> OLD.MaVe OR NEW.MaChiTiet <> OLD.MaChiTiet
       OR NEW.KyHieuVe <> OLD.KyHieuVe OR NEW.NgayPhatHanh <> OLD.NgayPhatHanh THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong thay doi thong tin dinh danh ve';
    END IF;
END$$

CREATE TRIGGER trg_danhgia_bi BEFORE INSERT ON DANHGIA FOR EACH ROW
BEGIN
    CALL sp_kiemtra_sosao(NEW.SoSao);
    IF NOT EXISTS (
        SELECT 1 FROM HANHTRINH h
        JOIN DONDATVE d ON d.MaDon = h.MaDon JOIN CHUYEN c ON c.MaChuyen = h.MaChuyen
        JOIN CHITIETDATVE ct ON ct.MaHanhTrinh = h.MaHanhTrinh JOIN VE v ON v.MaChiTiet = ct.MaChiTiet
        WHERE h.MaHanhTrinh = NEW.MaHanhTrinh AND d.MaTaiKhoan IS NOT NULL
          AND d.TrangThai IN ('Confirmed','Completed') AND c.TrangThai = 'Completed'
          AND ct.TrangThai = 'Confirmed' AND v.TrangThai = 'Issued'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hanh trinh chua du dieu kien danh gia';
    END IF;
END$$

CREATE TRIGGER trg_danhgia_bu BEFORE UPDATE ON DANHGIA FOR EACH ROW
BEGIN
    CALL sp_kiemtra_sosao(NEW.SoSao);
    IF NEW.MaHanhTrinh <> OLD.MaHanhTrinh THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khong doi hanh trinh cua danh gia';
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- VIII. CHUAN HOA DU LIEU CU
-- ============================================================

UPDATE TAIKHOAN
SET Email = NULLIF(LOWER(TRIM(Email)), ''),
    SoDienThoai = NULLIF(TRIM(SoDienThoai), '')
WHERE (Email = '' OR SoDienThoai = '')
  AND (NULLIF(TRIM(Email),'') IS NOT NULL OR NULLIF(TRIM(SoDienThoai),'') IS NOT NULL)
  AND (NULLIF(TRIM(SoDienThoai),'') IS NULL OR TRIM(SoDienThoai) REGEXP '^[+]?[0-9]{8,15}$');

-- ============================================================
-- IX. KIEM TRA CAI DAT
-- ============================================================

SELECT COUNT(*) AS SoBang
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE';

SELECT COUNT(*) AS SoTrigger
FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = DATABASE();

SELECT COUNT(*) AS SoProcedure
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE() AND ROUTINE_TYPE = 'PROCEDURE';

SELECT COUNT(*) AS SoKhoaNgoai
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE();

-- Ket qua mong doi: 20 bang, 37 trigger, 15 procedure, 25 khoa ngoai.