USE web_dulich;
SET NAMES utf8mb4;
SET SESSION time_zone = '+00:00';

-- PHAN 1: DU LIEU NEN TANG
START TRANSACTION;

-- 1. TAI KHOAN
-- Mat khau demo: TravelDemo123!
INSERT INTO TAIKHOAN (HoTen, Email, MatKhauHash, VaiTro, TrangThai)
VALUES
    ('Quản trị viên', 'admin@travelbooking.test',
     '$2y$12$5zPe8a4LwrTOrG6aFShv9enDyJgu9gjQho9Tt0ioPPBpBTCN/HJDi', 'Admin', 'Active'),
    ('Khách hàng mẫu', 'customer@travelbooking.test',
     '$2y$12$5zPe8a4LwrTOrG6aFShv9enDyJgu9gjQho9Tt0ioPPBpBTCN/HJDi', 'Customer', 'Active')
ON DUPLICATE KEY UPDATE Email = VALUES(Email);

-- 2. DIA PHUONG
INSERT INTO DIAPHUONG (TenDiaPhuong)
VALUES ('Thành phố Hồ Chí Minh'), ('Đà Nẵng'), ('Hà Nội')
ON DUPLICATE KEY UPDATE TenDiaPhuong = VALUES(TenDiaPhuong);

SET @HCM = (SELECT MaDiaPhuong FROM DIAPHUONG WHERE TenDiaPhuong = 'Thành phố Hồ Chí Minh');
SET @DN = (SELECT MaDiaPhuong FROM DIAPHUONG WHERE TenDiaPhuong = 'Đà Nẵng');
SET @HN = (SELECT MaDiaPhuong FROM DIAPHUONG WHERE TenDiaPhuong = 'Hà Nội');

-- 3. DIEM DON TRA
INSERT INTO DIEMDONTRA (KyHieuDiem, TenDiem, MaDiaPhuong, LoaiPhuongTien)
VALUES
    ('DEMO-BX-HCM', 'Bến xe TP.HCM - Demo', @HCM, 'Bus'),
    ('DEMO-BX-DN', 'Bến xe Đà Nẵng - Demo', @DN, 'Bus'),
    ('DEMO-SB-HCM', 'Sân bay TP.HCM - Demo', @HCM, 'Flight'),
    ('DEMO-SB-HN', 'Sân bay Hà Nội - Demo', @HN, 'Flight'),
    ('DEMO-GA-DN', 'Ga Đà Nẵng - Demo', @DN, 'Train'),
    ('DEMO-GA-HN', 'Ga Hà Nội - Demo', @HN, 'Train')
ON DUPLICATE KEY UPDATE KyHieuDiem = VALUES(KyHieuDiem);

-- 4. NHA CUNG CAP
INSERT INTO NHACUNGCAP (KyHieuNhaCungCap, TenNhaCungCap, MaDiaPhuong, HoatDong)
VALUES
    ('DEMO-BUS', 'Travel Express', @HCM, TRUE),
    ('DEMO-AIR', 'Travel Airlines', @HCM, TRUE),
    ('DEMO-TRAIN', 'Travel Railway', @HN, TRUE)
ON DUPLICATE KEY UPDATE KyHieuNhaCungCap = VALUES(KyHieuNhaCungCap);

SET @NCC_BUS = (SELECT MaNhaCungCap FROM NHACUNGCAP WHERE KyHieuNhaCungCap = 'DEMO-BUS');
SET @NCC_AIR = (SELECT MaNhaCungCap FROM NHACUNGCAP WHERE KyHieuNhaCungCap = 'DEMO-AIR');
SET @NCC_TRAIN = (SELECT MaNhaCungCap FROM NHACUNGCAP WHERE KyHieuNhaCungCap = 'DEMO-TRAIN');

-- 5. DICH VU NHA CUNG CAP
INSERT INTO DICHVUNHACUNGCAP (MaNhaCungCap, LoaiPhuongTien, ChinhSach)
VALUES
    (@NCC_BUS, 'Bus', 'Chính sách xe khách mẫu'),
    (@NCC_AIR, 'Flight', 'Chính sách máy bay mẫu'),
    (@NCC_TRAIN, 'Train', 'Chính sách tàu hỏa mẫu')
ON DUPLICATE KEY UPDATE LoaiPhuongTien = VALUES(LoaiPhuongTien);
COMMIT;

-- KIEM TRA PHAN 1
SELECT MaTaiKhoan, HoTen, Email, VaiTro FROM TAIKHOAN;
SELECT * FROM DIAPHUONG;
SELECT * FROM DIEMDONTRA;
SELECT * FROM NHACUNGCAP;
SELECT * FROM DICHVUNHACUNGCAP;

-- PHAN 2: TUYEN, PHUONG TIEN VA GHE
START TRANSACTION;

SET @BX_HCM = (SELECT MaDiem FROM DIEMDONTRA WHERE KyHieuDiem = 'DEMO-BX-HCM');
SET @BX_DN = (SELECT MaDiem FROM DIEMDONTRA WHERE KyHieuDiem = 'DEMO-BX-DN');
SET @SB_HCM = (SELECT MaDiem FROM DIEMDONTRA WHERE KyHieuDiem = 'DEMO-SB-HCM');
SET @SB_HN = (SELECT MaDiem FROM DIEMDONTRA WHERE KyHieuDiem = 'DEMO-SB-HN');
SET @GA_DN = (SELECT MaDiem FROM DIEMDONTRA WHERE KyHieuDiem = 'DEMO-GA-DN');
SET @GA_HN = (SELECT MaDiem FROM DIEMDONTRA WHERE KyHieuDiem = 'DEMO-GA-HN');

-- 6. TUYEN
INSERT INTO TUYEN (KyHieuTuyen, TenTuyen, MaNhaCungCap, LoaiPhuongTien,
    MaDiemDon, MaDiemTra, KhoangCachKm, ThoiGianDuKien, HoatDong)
VALUES
    ('DEMO-BUS-01', 'TP.HCM - Đà Nẵng', @NCC_BUS, 'Bus', @BX_HCM, @BX_DN, 950, 1200, TRUE),
    ('DEMO-BUS-02', 'Đà Nẵng - TP.HCM', @NCC_BUS, 'Bus', @BX_DN, @BX_HCM, 950, 1200, TRUE),
    ('DEMO-AIR-01', 'TP.HCM - Hà Nội', @NCC_AIR, 'Flight', @SB_HCM, @SB_HN, 1160, 120, TRUE),
    ('DEMO-AIR-02', 'Hà Nội - TP.HCM', @NCC_AIR, 'Flight', @SB_HN, @SB_HCM, 1160, 120, TRUE),
    ('DEMO-TRAIN-01', 'Đà Nẵng - Hà Nội', @NCC_TRAIN, 'Train', @GA_DN, @GA_HN, 790, 960, TRUE),
    ('DEMO-TRAIN-02', 'Hà Nội - Đà Nẵng', @NCC_TRAIN, 'Train', @GA_HN, @GA_DN, 790, 960, TRUE)
ON DUPLICATE KEY UPDATE KyHieuTuyen = VALUES(KyHieuTuyen);

-- 7. PHUONG TIEN
INSERT INTO PHUONGTIEN (KyHieuPhuongTien, MaNhaCungCap, LoaiPhuongTien, KieuPhuongTien, HoatDong)
VALUES
    ('DEMO-XE-01', @NCC_BUS, 'Bus', 'Xe khách ghế ngồi', TRUE),
    ('DEMO-MB-01', @NCC_AIR, 'Flight', 'Máy bay phổ thông', TRUE),
    ('DEMO-TAU-01', @NCC_TRAIN, 'Train', 'Tàu hỏa ghế mềm', TRUE)
ON DUPLICATE KEY UPDATE KyHieuPhuongTien = VALUES(KyHieuPhuongTien);

SET @XE = (SELECT MaPhuongTien FROM PHUONGTIEN
    WHERE KyHieuPhuongTien = 'DEMO-XE-01' AND MaNhaCungCap = @NCC_BUS);
SET @MAYBAY = (SELECT MaPhuongTien FROM PHUONGTIEN
    WHERE KyHieuPhuongTien = 'DEMO-MB-01' AND MaNhaCungCap = @NCC_AIR);
SET @TAU = (SELECT MaPhuongTien FROM PHUONGTIEN
    WHERE KyHieuPhuongTien = 'DEMO-TAU-01' AND MaNhaCungCap = @NCC_TRAIN);

-- 8. GHE XE KHACH
INSERT INTO GHE (MaPhuongTien, KyHieuGhe, LoaiGhe, KhoangToa, SoHang, KyHieuCot)
VALUES
    (@XE, '1A', 'Standard', '', 1, 'A'),
    (@XE, '1B', 'Standard', '', 1, 'B'),
    (@XE, '1C', 'Standard', '', 1, 'C'),
    (@XE, '1D', 'Standard', '', 1, 'D'),
    (@XE, '2A', 'Standard', '', 2, 'A'),
    (@XE, '2B', 'Standard', '', 2, 'B'),
    (@XE, '2C', 'Standard', '', 2, 'C'),
    (@XE, '2D', 'Standard', '', 2, 'D')
ON DUPLICATE KEY UPDATE KyHieuGhe = VALUES(KyHieuGhe);

-- 9. GHE MAY BAY
INSERT INTO GHE (MaPhuongTien, KyHieuGhe, LoaiGhe, KhoangToa, SoHang, KyHieuCot)
VALUES
    (@MAYBAY, '1A', 'Economy', '', 1, 'A'),
    (@MAYBAY, '1B', 'Economy', '', 1, 'B'),
    (@MAYBAY, '1C', 'Economy', '', 1, 'C'),
    (@MAYBAY, '1D', 'Economy', '', 1, 'D'),
    (@MAYBAY, '2A', 'Economy', '', 2, 'A'),
    (@MAYBAY, '2B', 'Economy', '', 2, 'B'),
    (@MAYBAY, '2C', 'Economy', '', 2, 'C'),
    (@MAYBAY, '2D', 'Economy', '', 2, 'D')
ON DUPLICATE KEY UPDATE KyHieuGhe = VALUES(KyHieuGhe);

-- 10. GHE TAU HOA
INSERT INTO GHE (MaPhuongTien, KyHieuGhe, LoaiGhe, KhoangToa, SoHang, KyHieuCot)
VALUES
    (@TAU, '1A', 'SoftSeat', 'T1', 1, 'A'),
    (@TAU, '1B', 'SoftSeat', 'T1', 1, 'B'),
    (@TAU, '1C', 'SoftSeat', 'T1', 1, 'C'),
    (@TAU, '1D', 'SoftSeat', 'T1', 1, 'D'),
    (@TAU, '2A', 'SoftSeat', 'T1', 2, 'A'),
    (@TAU, '2B', 'SoftSeat', 'T1', 2, 'B'),
    (@TAU, '2C', 'SoftSeat', 'T1', 2, 'C'),
    (@TAU, '2D', 'SoftSeat', 'T1', 2, 'D')
ON DUPLICATE KEY UPDATE KyHieuGhe = VALUES(KyHieuGhe);
COMMIT;

-- KIEM TRA PHAN 2
SELECT * FROM TUYEN;
SELECT * FROM PHUONGTIEN;
SELECT P.KyHieuPhuongTien, P.LoaiPhuongTien, COUNT(G.MaGhe) AS SoLuongGhe
FROM PHUONGTIEN P LEFT JOIN GHE G ON P.MaPhuongTien = G.MaPhuongTien
GROUP BY P.MaPhuongTien, P.KyHieuPhuongTien, P.LoaiPhuongTien;

-- PHAN 3: CHUYEN VA GHE THEO CHUYEN
START TRANSACTION;

-- 08h sang ngay mai theo gio Viet Nam, luu theo UTC
SET @Moc = TIMESTAMP(DATE_ADD(DATE(UTC_TIMESTAMP() + INTERVAL 7 HOUR),
    INTERVAL 1 DAY), '01:00:00');

-- 11. CHUYEN
INSERT INTO CHUYEN (KyHieuChuyen, MaTuyen, MaPhuongTien, ThoiGianKhoiHanh,
    ThoiGianDen, GiaVe, HanhLyXachTay, HanhLyKyGui, TrangThai)
SELECT D.KyHieuChuyen, T.MaTuyen, P.MaPhuongTien,
    DATE_ADD(@Moc, INTERVAL D.GioDi HOUR),
    DATE_ADD(DATE_ADD(@Moc, INTERVAL D.GioDi HOUR), INTERVAL T.ThoiGianDuKien MINUTE),
    D.GiaVe, D.HanhLyXachTay, D.HanhLyKyGui, 'Scheduled'
FROM (
    SELECT 'DEMO-CBUS-01' AS KyHieuChuyen, 'DEMO-BUS-01' AS KyHieuTuyen,
        'DEMO-XE-01' AS KyHieuPhuongTien, 0 AS GioDi, 450000 AS GiaVe,
        7 AS HanhLyXachTay, 20 AS HanhLyKyGui
    UNION ALL SELECT 'DEMO-CBUS-02', 'DEMO-BUS-02', 'DEMO-XE-01', 48, 450000, 7, 20
    UNION ALL SELECT 'DEMO-CAIR-01', 'DEMO-AIR-01', 'DEMO-MB-01', 2, 1500000, 7, 20
    UNION ALL SELECT 'DEMO-CAIR-02', 'DEMO-AIR-02', 'DEMO-MB-01', 50, 1600000, 7, 20
    UNION ALL SELECT 'DEMO-CTRAIN-01', 'DEMO-TRAIN-01', 'DEMO-TAU-01', 4, 750000, 10, 20
    UNION ALL SELECT 'DEMO-CTRAIN-02', 'DEMO-TRAIN-02', 'DEMO-TAU-01', 52, 800000, 10, 20
) D
JOIN TUYEN T ON T.KyHieuTuyen = D.KyHieuTuyen
JOIN PHUONGTIEN P ON P.KyHieuPhuongTien = D.KyHieuPhuongTien
    AND P.MaNhaCungCap = T.MaNhaCungCap AND P.LoaiPhuongTien = T.LoaiPhuongTien
LEFT JOIN CHUYEN C ON C.KyHieuChuyen = D.KyHieuChuyen
WHERE C.MaChuyen IS NULL;

-- 12. GHE THEO CHUYEN
INSERT INTO GHETHEOCHUYEN (MaChuyen, MaGhe, PhuThu, MoBan)
SELECT C.MaChuyen, G.MaGhe,
    CASE WHEN G.KyHieuCot IN ('A', 'D') THEN 20000 ELSE 0 END, TRUE
FROM CHUYEN C
JOIN GHE G ON G.MaPhuongTien = C.MaPhuongTien
LEFT JOIN GHETHEOCHUYEN GC ON GC.MaChuyen = C.MaChuyen AND GC.MaGhe = G.MaGhe
WHERE C.KyHieuChuyen IN ('DEMO-CBUS-01', 'DEMO-CBUS-02', 'DEMO-CAIR-01',
    'DEMO-CAIR-02', 'DEMO-CTRAIN-01', 'DEMO-CTRAIN-02')
    AND GC.MaChuyen IS NULL;
COMMIT;

-- KIEM TRA PHAN 3
SELECT C.KyHieuChuyen, T.TenTuyen, T.LoaiPhuongTien,
    DATE_ADD(C.ThoiGianKhoiHanh, INTERVAL 7 HOUR) AS KhoiHanhVN,
    DATE_ADD(C.ThoiGianDen, INTERVAL 7 HOUR) AS GioDenVN, C.GiaVe, C.TrangThai
FROM CHUYEN C JOIN TUYEN T ON C.MaTuyen = T.MaTuyen;

SELECT C.KyHieuChuyen, COUNT(GC.MaGhe) AS TongSoGhe, SUM(GC.MoBan = 1) AS SoGheMoBan
FROM CHUYEN C JOIN GHETHEOCHUYEN GC ON C.MaChuyen = GC.MaChuyen
GROUP BY C.MaChuyen, C.KyHieuChuyen;
SELECT COUNT(*) AS TongSoChuyen FROM CHUYEN;
SELECT COUNT(*) AS TongGheTheoChuyen FROM GHETHEOCHUYEN;

-- PHAN 4: DU LIEU UU DAI
START TRANSACTION;

INSERT INTO UUDAI (MaApDung, TenUuDai, LoaiPhuongTien, LoaiGiamGia,
    GiaTriGiam, GiamToiDa, GiaTriDonToiThieu, GioiHanLuotDung, GioiHanMoiKhach,
    NgayBatDau, NgayKetThuc, HoatDong)
VALUES
    ('WELCOME10', 'Ưu đãi chào mừng', NULL, 'Percentage', 10, 100000, 300000, 100, 1,
     UTC_TIMESTAMP() - INTERVAL 1 DAY, UTC_TIMESTAMP() + INTERVAL 90 DAY, TRUE),
    ('BUS50K', 'Giảm 50K vé xe khách', 'Bus', 'FixedAmount', 50000, NULL, 300000, 100, 2,
     UTC_TIMESTAMP() - INTERVAL 1 DAY, UTC_TIMESTAMP() + INTERVAL 90 DAY, TRUE),
    ('FLIGHT15', 'Giảm 15% vé máy bay', 'Flight', 'Percentage', 15, 300000, 1000000, 50, 1,
     UTC_TIMESTAMP() - INTERVAL 1 DAY, UTC_TIMESTAMP() + INTERVAL 90 DAY, TRUE),
    ('TRAIN100K', 'Giảm 100K vé tàu hỏa', 'Train', 'FixedAmount', 100000, NULL, 500000, 50, 2,
     UTC_TIMESTAMP() - INTERVAL 1 DAY, UTC_TIMESTAMP() + INTERVAL 90 DAY, TRUE),
    ('EXPIRED20', 'Ưu đãi đã hết hạn', NULL, 'Percentage', 20, 200000, 300000, 100, 1,
     UTC_TIMESTAMP() - INTERVAL 30 DAY, UTC_TIMESTAMP() - INTERVAL 1 DAY, FALSE)
ON DUPLICATE KEY UPDATE MaApDung = VALUES(MaApDung);
COMMIT;

-- KIEM TRA PHAN 4
SELECT MaUuDai, MaApDung, TenUuDai, LoaiPhuongTien, LoaiGiamGia,
    GiaTriGiam, GiamToiDa, GiaTriDonToiThieu,
    CASE
        WHEN NgayKetThuc <= UTC_TIMESTAMP() THEN 'Het han'
        WHEN HoatDong = 0 THEN 'Ngung hoat dong'
        WHEN NgayBatDau > UTC_TIMESTAMP() THEN 'Chua bat dau'
        ELSE 'Con hieu luc'
    END AS TinhTrang
FROM UUDAI;
SELECT COUNT(*) AS TongSoUuDai FROM UUDAI;

-- PHAN 5: DU LIEU NGHIEP VU DAT VE
USE web_dulich;
SET NAMES utf8mb4;
SET SESSION time_zone = '+00:00';

-- Bang tam quan ly don mau
DROP TEMPORARY TABLE IF EXISTS tmp_seed_don;
CREATE TEMPORARY TABLE tmp_seed_don (
    MaTraCuu VARCHAR(30) PRIMARY KEY,
    MaTaiKhoan INT, MaChuyen INT, MaGhe INT,
    GiaVe BIGINT, PhuThu BIGINT,
    MaDon INT NULL, MaHanhTrinh INT NULL,
    MaHanhKhach INT NULL, MaChiTiet INT NULL
);
START TRANSACTION;

-- Chon ghe trong, khong tao lai don da ton tai
INSERT INTO tmp_seed_don (MaTraCuu, MaTaiKhoan, MaChuyen, MaGhe, GiaVe, PhuThu)
SELECT D.MaTraCuu, TK.MaTaiKhoan, C.MaChuyen, G.MaGhe, C.GiaVe, GC.PhuThu
FROM (
    SELECT 'DEMO-DON-01' AS MaTraCuu, '1A' AS KyHieuGhe
    UNION ALL SELECT 'DEMO-DON-02', '1B'
) D
JOIN TAIKHOAN TK ON TK.Email = 'customer@travelbooking.test' AND TK.TrangThai = 'Active'
JOIN CHUYEN C ON C.KyHieuChuyen = 'DEMO-CBUS-01'
JOIN GHE G ON G.MaPhuongTien = C.MaPhuongTien
    AND G.KyHieuGhe = D.KyHieuGhe AND G.KhoangToa = ''
JOIN GHETHEOCHUYEN GC ON GC.MaChuyen = C.MaChuyen AND GC.MaGhe = G.MaGhe
WHERE C.TrangThai = 'Scheduled'
    AND C.ThoiGianKhoiHanh > UTC_TIMESTAMP() + INTERVAL 5 MINUTE
    AND GC.MoBan = TRUE
    AND NOT EXISTS (
        SELECT 1 FROM DONDATVE DD WHERE DD.MaTraCuu = D.MaTraCuu
    )
    AND NOT EXISTS (
        SELECT 1 FROM CHITIETDATVE CT
        WHERE CT.MaChuyen = C.MaChuyen AND CT.MaGhe = G.MaGhe
            AND CT.TrangThai IN ('Held', 'Confirmed')
    );

-- 13. DON DAT VE
INSERT INTO DONDATVE (MaTraCuu, MaTaiKhoan, MaUuDai, LoaiPhuongTien,
    KieuHanhTrinh, TenLienHe, EmailLienHe, DienThoaiLienHe,
    TienVe, Thue, PhiDichVu, PhiBoSung, TienGiam, TrangThai)
SELECT MaTraCuu, MaTaiKhoan, NULL, 'Bus', 'OneWay',
    'Khách hàng mẫu', 'customer@travelbooking.test', '0900000001',
    GiaVe, 0, 0, PhuThu, 0, 'PendingConfirmation'
FROM tmp_seed_don;

UPDATE tmp_seed_don S JOIN DONDATVE D ON D.MaTraCuu = S.MaTraCuu
SET S.MaDon = D.MaDon;

-- 14. HANH TRINH
INSERT INTO HANHTRINH (MaDon, MaChuyen, ChieuDi)
SELECT MaDon, MaChuyen, 'Outbound' FROM tmp_seed_don;

UPDATE tmp_seed_don S
JOIN HANHTRINH H ON H.MaDon = S.MaDon AND H.ChieuDi = 'Outbound'
SET S.MaHanhTrinh = H.MaHanhTrinh;

-- 15. HANH KHACH
INSERT INTO HANHKHACH (MaDon, HoTen, NgaySinh, LoaiHanhKhach, QuocTich)
SELECT MaDon,
    CASE WHEN MaTraCuu = 'DEMO-DON-01' THEN 'Nguyễn Văn An' ELSE 'Trần Thị Bình' END,
    '2004-01-01', 'Adult', 'Việt Nam'
FROM tmp_seed_don;

UPDATE tmp_seed_don S JOIN HANHKHACH H ON H.MaDon = S.MaDon
SET S.MaHanhKhach = H.MaHanhKhach;

-- 16. CHI TIET DAT VE VA GIU GHE
INSERT INTO CHITIETDATVE (MaDon, MaHanhTrinh, MaHanhKhach, MaChuyen, MaGhe,
    GiaVeLucDat, PhuThuGhe, HanhLyMuaThem, PhiHanhLy, TrangThai)
SELECT MaDon, MaHanhTrinh, MaHanhKhach, MaChuyen, MaGhe,
    GiaVe, PhuThu, 0, 0, 'Held'
FROM tmp_seed_don;

UPDATE tmp_seed_don S
JOIN CHITIETDATVE CT ON CT.MaDon = S.MaDon AND CT.MaGhe = S.MaGhe
SET S.MaChiTiet = CT.MaChiTiet;

-- 17. THANH TOAN GIA LAP
INSERT INTO THANHTOAN (MaDon, MaLanThu, SoTien, PhuongThuc,
    CongThanhToan, TrangThai, DaXacNhanDon)
SELECT MaDon, CONCAT('PAY-', MaTraCuu), GiaVe + PhuThu,
    'BankTransfer', 'Demo', 'Pending', FALSE
FROM tmp_seed_don;

-- Thanh toan thanh cong
UPDATE THANHTOAN TT JOIN tmp_seed_don S ON TT.MaLanThu = CONCAT('PAY-', S.MaTraCuu)
SET TT.MaGiaoDich = CONCAT('TX-', S.MaTraCuu), TT.TrangThai = 'Success',
    TT.NgayThanhToan = UTC_TIMESTAMP(), TT.DaXacNhanDon = TRUE;

-- Xac nhan ghe va don
UPDATE CHITIETDATVE CT JOIN tmp_seed_don S ON CT.MaChiTiet = S.MaChiTiet
SET CT.TrangThai = 'Confirmed';

UPDATE DONDATVE D JOIN tmp_seed_don S ON D.MaDon = S.MaDon
SET D.TrangThai = 'Confirmed';

-- 18. PHAT HANH VE
INSERT INTO VE (MaChiTiet, KyHieuVe, TrangThai)
SELECT MaChiTiet, CONCAT('VE-', MaTraCuu), 'Issued' FROM tmp_seed_don;

-- 19. HUY DON VA HOAN TIEN GIA LAP
UPDATE DONDATVE D JOIN tmp_seed_don S ON D.MaDon = S.MaDon
SET D.TrangThai = 'Cancelled', D.NgayHuy = UTC_TIMESTAMP(),
    D.LyDoHuy = 'Khách hàng hủy vé mẫu'
WHERE S.MaTraCuu = 'DEMO-DON-02';

-- Vo hieu hoa ve
UPDATE VE V JOIN tmp_seed_don S ON V.MaChiTiet = S.MaChiTiet
SET V.TrangThai = 'Invalid' WHERE S.MaTraCuu = 'DEMO-DON-02';

-- Giai phong ghe
UPDATE CHITIETDATVE CT JOIN tmp_seed_don S ON CT.MaChiTiet = S.MaChiTiet
SET CT.TrangThai = 'Released' WHERE S.MaTraCuu = 'DEMO-DON-02';

-- Yeu cau hoan tien
UPDATE THANHTOAN TT JOIN tmp_seed_don S ON TT.MaLanThu = CONCAT('PAY-', S.MaTraCuu)
SET TT.TrangThai = 'RefundPending' WHERE S.MaTraCuu = 'DEMO-DON-02';

-- Hoan tien thanh cong
UPDATE THANHTOAN TT JOIN tmp_seed_don S ON TT.MaLanThu = CONCAT('PAY-', S.MaTraCuu)
SET TT.TrangThai = 'Refunded', TT.NgayHoanTien = UTC_TIMESTAMP(),
    TT.MaGiaoDichHoanTien = CONCAT('REFUND-', S.MaTraCuu)
WHERE S.MaTraCuu = 'DEMO-DON-02';

-- 20. DANH GIA
-- Chi danh gia khi don va chuyen da hoan thanh, ve con hieu luc
INSERT INTO DANHGIA (MaHanhTrinh, SoSao, NoiDung, TrangThai)
SELECT H.MaHanhTrinh, 5, 'Chuyến đi tốt, dịch vụ thuận tiện.', 'Published'
FROM HANHTRINH H
JOIN DONDATVE D ON D.MaDon = H.MaDon
JOIN CHUYEN C ON C.MaChuyen = H.MaChuyen
WHERE D.MaTraCuu = 'DEMO-DON-01' AND D.MaTaiKhoan IS NOT NULL
    AND D.TrangThai = 'Completed' AND C.TrangThai = 'Completed'
    AND EXISTS (
        SELECT 1 FROM CHITIETDATVE CT
        JOIN VE V ON V.MaChiTiet = CT.MaChiTiet
        WHERE CT.MaHanhTrinh = H.MaHanhTrinh
            AND CT.TrangThai = 'Confirmed' AND V.TrangThai = 'Issued'
    )
    AND NOT EXISTS (
        SELECT 1 FROM DANHGIA DG WHERE DG.MaHanhTrinh = H.MaHanhTrinh
    );
COMMIT;
DROP TEMPORARY TABLE IF EXISTS tmp_seed_don;

-- PHAN 6: KIEM TRA DU LIEU NGHIEP VU

-- Don dat ve
SELECT MaTraCuu, TenLienHe, TienVe, PhiBoSung, TienGiam, TongTien, TrangThai
FROM DONDATVE WHERE MaTraCuu IN ('DEMO-DON-01', 'DEMO-DON-02');

-- Thanh toan
SELECT D.MaTraCuu, TT.SoTien, TT.PhuongThuc, TT.TrangThai,
    TT.NgayThanhToan, TT.NgayHoanTien
FROM THANHTOAN TT JOIN DONDATVE D ON TT.MaDon = D.MaDon
WHERE D.MaTraCuu IN ('DEMO-DON-01', 'DEMO-DON-02');

-- Ve va ghe
SELECT D.MaTraCuu, C.KyHieuChuyen, G.KyHieuGhe, V.KyHieuVe,
    CT.TrangThai AS TrangThaiGhe, V.TrangThai AS TrangThaiVe
FROM VE V
JOIN CHITIETDATVE CT ON V.MaChiTiet = CT.MaChiTiet
JOIN DONDATVE D ON D.MaDon = CT.MaDon
JOIN CHUYEN C ON C.MaChuyen = CT.MaChuyen
JOIN GHE G ON G.MaGhe = CT.MaGhe
WHERE D.MaTraCuu IN ('DEMO-DON-01', 'DEMO-DON-02');

-- PHAN 7: THONG KE TOAN BO DU LIEU MAU
SELECT 'TAIKHOAN' AS TenBang, COUNT(*) AS SoLuong FROM TAIKHOAN
UNION ALL SELECT 'DATLAIMATKHAU', COUNT(*) FROM DATLAIMATKHAU
UNION ALL SELECT 'LIENKETDANGNHAP', COUNT(*) FROM LIENKETDANGNHAP
UNION ALL SELECT 'DIAPHUONG', COUNT(*) FROM DIAPHUONG
UNION ALL SELECT 'DIEMDONTRA', COUNT(*) FROM DIEMDONTRA
UNION ALL SELECT 'NHACUNGCAP', COUNT(*) FROM NHACUNGCAP
UNION ALL SELECT 'DICHVUNHACUNGCAP', COUNT(*) FROM DICHVUNHACUNGCAP
UNION ALL SELECT 'TUYEN', COUNT(*) FROM TUYEN
UNION ALL SELECT 'PHUONGTIEN', COUNT(*) FROM PHUONGTIEN
UNION ALL SELECT 'GHE', COUNT(*) FROM GHE
UNION ALL SELECT 'CHUYEN', COUNT(*) FROM CHUYEN
UNION ALL SELECT 'GHETHEOCHUYEN', COUNT(*) FROM GHETHEOCHUYEN
UNION ALL SELECT 'UUDAI', COUNT(*) FROM UUDAI
UNION ALL SELECT 'DONDATVE', COUNT(*) FROM DONDATVE
UNION ALL SELECT 'HANHTRINH', COUNT(*) FROM HANHTRINH
UNION ALL SELECT 'HANHKHACH', COUNT(*) FROM HANHKHACH
UNION ALL SELECT 'CHITIETDATVE', COUNT(*) FROM CHITIETDATVE
UNION ALL SELECT 'THANHTOAN', COUNT(*) FROM THANHTOAN
UNION ALL SELECT 'VE', COUNT(*) FROM VE
UNION ALL SELECT 'DANHGIA', COUNT(*) FROM DANHGIA;