USE web_dulich;
SET SESSION time_zone = '+00:00';

-- 1. Don da xac nhan nhung khong co thanh toan hop le
SELECT d.MaDon, d.MaTraCuu, d.TrangThai, d.TongTien
FROM DONDATVE d
WHERE d.TrangThai IN ('Confirmed','Completed')
AND NOT EXISTS (
    SELECT 1 FROM THANHTOAN p
    WHERE p.MaDon = d.MaDon AND p.TrangThai = 'Success'
      AND p.DaXacNhanDon = 1 AND p.SoTien = d.TongTien
);

-- 2. Ve con hieu luc nhung don hoac ghe khong hop le
SELECT v.MaVe, ct.MaChiTiet, ct.TrangThai AS TrangThaiGhe,
       d.TrangThai AS TrangThaiDon
FROM VE v
JOIN CHITIETDATVE ct ON v.MaChiTiet = ct.MaChiTiet
JOIN DONDATVE d ON ct.MaDon = d.MaDon
WHERE v.TrangThai = 'Issued'
AND (
    ct.TrangThai <> 'Confirmed'
    OR d.TrangThai NOT IN ('Confirmed','Completed')
    OR NOT EXISTS (
        SELECT 1 FROM THANHTOAN p
        WHERE p.MaDon = d.MaDon AND p.TrangThai = 'Success'
          AND p.DaXacNhanDon = 1 AND p.SoTien = d.TongTien
    )
);

-- 3. Ghe het han nhung chua duoc giai phong
SELECT MaChiTiet, MaDon, MaChuyen, MaGhe, HetHanGiuGhe
FROM CHITIETDATVE
WHERE TrangThai = 'Held' AND HetHanGiuGhe <= UTC_TIMESTAMP();

-- 4. Han giu ghe bat thuong
SELECT MaChiTiet, MaDon, MaGhe, HetHanGiuGhe
FROM CHITIETDATVE
WHERE TrangThai = 'Held'
AND (HetHanGiuGhe IS NULL OR HetHanGiuGhe > UTC_TIMESTAMP() + INTERVAL 15 MINUTE);

-- 5. Tai khoan co thong tin lien he rong
SELECT MaTaiKhoan, HoTen, Email, SoDienThoai
FROM TAIKHOAN
WHERE Email = '' OR SoDienThoai = ''
   OR (Email IS NULL AND SoDienThoai IS NULL);

-- 6. Ghe khong thuoc phuong tien cua chuyen
SELECT gt.MaChuyen, gt.MaGhe, c.MaPhuongTien AS PhuongTienChuyen,
       g.MaPhuongTien AS PhuongTienGhe
FROM GHETHEOCHUYEN gt
JOIN CHUYEN c ON gt.MaChuyen = c.MaChuyen
JOIN GHE g ON gt.MaGhe = g.MaGhe
WHERE c.MaPhuongTien <> g.MaPhuongTien;

-- 7. Phuong tien co lich chay chong lan
SELECT c1.MaPhuongTien, c1.MaChuyen AS Chuyen1, c2.MaChuyen AS Chuyen2,
       c1.ThoiGianKhoiHanh AS KhoiHanh1, c1.ThoiGianDen AS Den1,
       c2.ThoiGianKhoiHanh AS KhoiHanh2, c2.ThoiGianDen AS Den2
FROM CHUYEN c1
JOIN CHUYEN c2 ON c1.MaPhuongTien = c2.MaPhuongTien AND c1.MaChuyen < c2.MaChuyen
WHERE c1.TrangThai <> 'Cancelled' AND c2.TrangThai <> 'Cancelled'
  AND c1.ThoiGianKhoiHanh < c2.ThoiGianDen
  AND c1.ThoiGianDen > c2.ThoiGianKhoiHanh;

-- 8. Tong tien don da xac nhan khong khop
SELECT d.MaDon, d.TienVe, d.PhiBoSung,
       COALESCE(SUM(ct.GiaVeLucDat),0) AS TienVeThucTe,
       COALESCE(SUM(ct.PhuThuGhe + ct.PhiHanhLy),0) AS PhiBoSungThucTe
FROM DONDATVE d
LEFT JOIN CHITIETDATVE ct ON d.MaDon = ct.MaDon AND ct.TrangThai = 'Confirmed'
WHERE d.TrangThai IN ('Confirmed','Completed')
GROUP BY d.MaDon, d.TienVe, d.PhiBoSung
HAVING TienVe <> TienVeThucTe OR PhiBoSung <> PhiBoSungThucTe;

-- 9. Don da xac nhan nhung thieu ghe
SELECT d.MaDon, h.MaHanhTrinh, hk.MaHanhKhach
FROM DONDATVE d
JOIN HANHTRINH h ON h.MaDon = d.MaDon
JOIN HANHKHACH hk ON hk.MaDon = d.MaDon
WHERE d.TrangThai IN ('Confirmed','Completed')
AND NOT EXISTS (
    SELECT 1 FROM CHITIETDATVE ct
    WHERE ct.MaHanhTrinh = h.MaHanhTrinh
      AND ct.MaHanhKhach = hk.MaHanhKhach AND ct.TrangThai = 'Confirmed'
);

-- 10. Hanh trinh khu hoi khong hop le
SELECT h1.MaDon, h1.MaChuyen AS ChuyenDi, h2.MaChuyen AS ChuyenVe
FROM HANHTRINH h1
JOIN HANHTRINH h2 ON h1.MaDon = h2.MaDon
JOIN CHUYEN c1 ON c1.MaChuyen = h1.MaChuyen
JOIN CHUYEN c2 ON c2.MaChuyen = h2.MaChuyen
JOIN TUYEN t1 ON t1.MaTuyen = c1.MaTuyen
JOIN TUYEN t2 ON t2.MaTuyen = c2.MaTuyen
WHERE h1.ChieuDi = 'Outbound' AND h2.ChieuDi = 'Return'
AND (
    t1.MaDiemDon <> t2.MaDiemTra OR t1.MaDiemTra <> t2.MaDiemDon
    OR c2.ThoiGianKhoiHanh < c1.ThoiGianDen
);

-- 11. Don dang cho xac nhan nhung chua du ghe
-- Co the la don dang chon ghe, khong nhat thiet la loi.
SELECT d.MaDon, d.MaTraCuu, hk.MaHanhKhach, h.MaHanhTrinh
FROM DONDATVE d
JOIN HANHKHACH hk ON hk.MaDon = d.MaDon
JOIN HANHTRINH h ON h.MaDon = d.MaDon
WHERE d.TrangThai = 'PendingConfirmation'
AND NOT EXISTS (
    SELECT 1 FROM CHITIETDATVE ct
    WHERE ct.MaHanhKhach = hk.MaHanhKhach AND ct.MaHanhTrinh = h.MaHanhTrinh
      AND ct.TrangThai = 'Held' AND ct.HetHanGiuGhe > UTC_TIMESTAMP()
);

-- 12. Don da huy nhung van chiem ghe
SELECT d.MaDon, d.TrangThai AS TrangThaiDon,
       ct.MaChiTiet, ct.MaGhe, ct.TrangThai AS TrangThaiGhe
FROM DONDATVE d JOIN CHITIETDATVE ct ON ct.MaDon = d.MaDon
WHERE d.TrangThai IN ('Cancelled','Expired') AND ct.TrangThai IN ('Held','Confirmed');

-- 13. Don da huy nhung tien chua duoc xu ly
SELECT d.MaDon, d.TrangThai AS TrangThaiDon,
       p.MaThanhToan, p.SoTien, p.TrangThai AS TrangThaiThanhToan
FROM DONDATVE d JOIN THANHTOAN p ON p.MaDon = d.MaDon
WHERE d.TrangThai IN ('Cancelled','Expired') AND p.TrangThai = 'Success';

-- 14. Nhieu giao dich dang xu ly tren cung mot don
SELECT MaDon, COUNT(*) AS SoGiaoDich
FROM THANHTOAN
WHERE TrangThai IN ('Pending','Processing')
GROUP BY MaDon HAVING COUNT(*) > 1;

-- 15. Ghe co han giu lon hon han giu som nhat cua don
SELECT ct.MaDon, ct.MaChiTiet, ct.HetHanGiuGhe, h.HanGiuSomNhat
FROM CHITIETDATVE ct
JOIN (
    SELECT MaDon, MIN(HetHanGiuGhe) AS HanGiuSomNhat
    FROM CHITIETDATVE GROUP BY MaDon
) h ON h.MaDon = ct.MaDon
WHERE ct.TrangThai = 'Held' AND ct.HetHanGiuGhe > h.HanGiuSomNhat;

-- 16. Giao dich Pending/Processing can doi soat
-- 5 phut la nguong de kiem tra, khong phai tu dong het han.
SELECT p.MaThanhToan, p.MaDon, p.MaLanThu, p.MaGiaoDich,
       p.CongThanhToan, p.TrangThai, p.NgayTao,
       TIMESTAMPDIFF(MINUTE,p.NgayTao,UTC_TIMESTAMP()) AS SoPhutCho
FROM THANHTOAN p
WHERE p.TrangThai IN ('Pending','Processing')
  AND p.NgayTao <= UTC_TIMESTAMP() - INTERVAL 5 MINUTE;

-- 17. Don da het han nhung giao dich van dang xu ly
SELECT p.MaThanhToan, p.MaDon, p.MaLanThu, p.TrangThai
FROM THANHTOAN p JOIN DONDATVE d ON d.MaDon = p.MaDon
WHERE p.TrangThai IN ('Pending','Processing')
  AND d.TrangThai IN ('Expired','Cancelled');

-- 18. Giao dich dang cho hoan tien
SELECT MaThanhToan, MaDon, MaGiaoDich, SoTien, NgayThanhToan
FROM THANHTOAN
WHERE TrangThai = 'RefundPending';