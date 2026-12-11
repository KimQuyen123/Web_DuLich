# TRAVELBOOKING – QUY TẮC LẬP TRÌNH

## 1. Công nghệ

- PHP, Laravel 11.
- MySQL 5.7.44.
- Docker Desktop.
- Database: web_dulich.
- Mã hóa ký tự: utf8mb4.
- Database lưu giờ UTC; giao diện hiển thị giờ Việt Nam.

## 2. Cài đặt database

Chạy TravelBooking.sql bằng MySQL Client hoặc công cụ hỗ trợ DELIMITER.

Không truyền toàn bộ script vào DB::unprepared(). Nếu sử dụng migration, cần thực thi từng câu lệnh tạo procedure và trigger riêng.

Sao lưu database và tạm dừng website trước khi nâng cấp. Khi thay đổi cấu trúc bảng, sử dụng ALTER TABLE hoặc migration.

## 3. Quy trình đặt vé

1. Tìm chuyến và chốt số lượng hành khách.
2. Tạo DONDATVE ở trạng thái PendingConfirmation.
3. Tạo đầy đủ HANHTRINH và HANHKHACH.
4. Chọn và giữ ghế.
5. Hoàn thiện thông tin hành khách.
6. Tính tổng tiền và áp dụng ưu đãi.
7. Thanh toán.
8. Xác nhận đơn và phát hành vé.

Đơn một chiều có Outbound. Đơn khứ hồi phải có cả Outbound và Return trước khi giữ ghế.

Sau lần giữ ghế đầu tiên, không được thêm hoặc bớt hành khách, đổi chuyến hay đổi hành trình trong cùng đơn. Khách phải hủy đơn cũ và tạo đơn mới.

## 4. Chọn và giữ ghế

- MySQL tự tính HetHanGiuGhe, tối đa 15 phút.
- PHP không cần truyền HetHanGiuGhe khi INSERT.
- Ghế chọn thêm không được gia hạn đơn.
- Đổi ghế bằng cách chuyển ghế cũ sang Released và tạo chi tiết mới.
- Không xóa lịch sử giữ ghế.
- Giải phóng ghế hết hạn trước khi cho khách khác đặt.
- Giao diện lấy thời hạn giữ ghế từ database.

Khi đơn hết hạn, chuyển đơn sang Expired và giải phóng toàn bộ ghế Held. Không tiếp tục đặt trên đơn đã hết hạn.

## 5. Tính tiền

TienVe = SUM(GiaVeLucDat).

PhiBoSung = SUM(PhuThuGhe + PhiHanhLy).

TongTien = TienVe + Thue + PhiDichVu + PhiBoSung − TienGiam.

Chỉ tính các chi tiết đặt vé còn hiệu lực. Thuế, phí dịch vụ, hành lý và ưu đãi phải được kiểm tra tại server.

Không lấy số tiền từ frontend làm giá trị thanh toán chính thức. Không ghi trực tiếp vào cột TongTien.

## 6. Ưu đãi

Kiểm tra trạng thái hoạt động, thời hạn, loại phương tiện, giá trị đơn tối thiểu, giới hạn lượt dùng và giới hạn trên mỗi tài khoản.

Khóa bản ghi UUDAI trong transaction khi kiểm tra và giữ suất ưu đãi. Tính cả những đơn đang giữ suất hợp lệ.

Khách vãng lai không sử dụng ưu đãi có giới hạn theo tài khoản.

## 7. Thanh toán

Trước khi gọi cổng thanh toán:

- Kiểm tra đủ hành trình, hành khách và ghế.
- Kiểm tra thông tin hành khách đã hoàn thiện.
- Kiểm tra hạn giữ ghế và tổng tiền.
- Tạo THANHTOAN với trạng thái Pending trong transaction.
- Commit trước khi gọi API thanh toán.

Khi nhận kết quả thanh toán thành công, xác minh chữ ký, mã giao dịch, số tiền và trạng thái từ cổng thanh toán.

Thứ tự cập nhật trong cùng transaction:

1. THANHTOAN → Success, DaXacNhanDon = 1.
2. CHITIETDATVE → Confirmed.
3. DONDATVE → Confirmed.
4. INSERT VE với trạng thái Issued.
5. COMMIT.

Nếu xảy ra lỗi, rollback toàn bộ. Nếu tiền đã được thu nhưng không thể phát hành vé, ghi nhận RefundPending trong transaction khác và thực hiện hoàn tiền.

Callback lặp lại không được phát hành vé hoặc hoàn tiền hai lần.

## 8. Xử lý giao dịch Pending bị bỏ dở

Chạy tác vụ kiểm tra định kỳ, đề xuất mỗi phút.

Các giao dịch Pending hoặc Processing quá 5 phút được đưa vào danh sách đối soát. Đây chỉ là ngưỡng kiểm tra, không phải thời hạn tự động chuyển Expired.

Dùng MaLanThu hoặc MaGiaoDich để truy vấn trạng thái từ cổng thanh toán:

- Đã thanh toán: xử lý xác nhận đơn nếu ghế còn hiệu lực.
- Đã thanh toán nhưng đơn hết hạn: chuyển RefundPending.
- Thất bại: chuyển Failed.
- Cổng xác nhận hết hạn hoặc đã hủy: chuyển Expired.
- Chưa xác định: giữ trạng thái hiện tại và tiếp tục đối soát.

Chỉ tạo giao dịch mới khi giao dịch cũ đã kết thúc hợp lệ, đơn còn hiệu lực và đủ ghế.

Nếu đơn hết hạn, giải phóng ghế và yêu cầu khách tạo đơn mới, kể cả khi kết quả thanh toán cũ chưa xác định. Tiếp tục đối soát giao dịch cũ để xử lý khoản tiền đến muộn.

Nếu một giao dịch chưa xác nhận đơn đã phải hoàn tiền, ưu tiên đóng đơn cũ và tạo đơn mới thay vì tiếp tục thanh toán trên đơn đó.

Không tự ý đánh dấu giao dịch thất bại chỉ vì khách đóng trình duyệt.

## 9. Hủy đơn và hoàn tiền

Kiểm tra quyền người dùng, trạng thái đơn và chính sách nhà cung cấp.

Trong cùng transaction:

1. DONDATVE → Cancelled, cập nhật NgayHuy và LyDoHuy.
2. VE → Invalid nếu đã phát hành.
3. CHITIETDATVE → Released.
4. THANHTOAN đã thu tiền → RefundPending.

Sau khi cổng thanh toán xác nhận hoàn tiền, cập nhật Refunded, NgayHoanTien và MaGiaoDichHoanTien.

Không xóa vé, chi tiết đặt vé hoặc giao dịch cũ.

## 10. Quản lý tuyến và chuyến

Cho phép tuyến nội tỉnh, miễn điểm đón và điểm trả khác nhau.

Phương tiện phải cùng nhà cung cấp và loại phương tiện với tuyến.

Khi thêm hoặc sửa lịch chuyến, khóa bản ghi PHUONGTIEN trước khi kiểm tra thời gian chồng lấn.

Không tùy ý đổi tuyến, phương tiện hoặc lịch của chuyến đã có đơn. Khi hủy chuyến phải xử lý toàn bộ đơn và vé liên quan.

## 11. Đánh giá

Chỉ tài khoản đứng tên đơn được đánh giá hành trình đã hoàn thành và có vé hợp lệ.

Mỗi hành trình được đánh giá một lần. Khách có thể chỉ chấm sao mà không nhập nội dung.

## 12. Bảo mật và transaction

- Sử dụng Prepared Statements hoặc Query Builder.
- Băm mật khẩu và bảo vệ OTP.
- Mã hóa giấy tờ hành khách.
- Không dùng tài khoản root để kết nối website.
- Không cho người dùng tự cấp quyền Admin.
- Kiểm tra quyền truy cập và quyền sở hữu đơn tại server.
- Khóa đơn, giao dịch và ghế theo thứ tự nhất quán trong transaction.
- Sử dụng truy vấn khóa phù hợp để đọc dữ liệu mới nhất.
- Retry transaction khi xảy ra deadlock.
- Không gọi API bên ngoài trong transaction đang giữ khóa.

Trigger và Stored Procedure không thay thế transaction trong PHP.

## 13. Phạm vi đồ án

- Hỗ trợ xe khách, máy bay và tàu hỏa.
- Hỗ trợ đặt vé một chiều và khứ hồi.
- Mỗi hành khách có một ghế trên mỗi hành trình.
- Chưa hỗ trợ giá riêng theo độ tuổi.
- Chưa hỗ trợ hành khách không có ghế riêng.
- Chỉ hỗ trợ hoàn tiền toàn phần.
- Đổi chuyến hoặc số lượng khách sau khi giữ ghế phải tạo đơn mới.

## 14. Kiểm tra dữ liệu

Chạy kiemtra_dulieu.sql khi cần kiểm thử và đối soát.

Không mặc định mọi dòng trả về là lỗi, vì một số truy vấn hiển thị đơn đang chọn ghế, giao dịch đang xử lý hoặc khoản tiền chờ hoàn trả.