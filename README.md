# Web_DuLich – TravelBooking

Website đặt vé phương tiện du lịch.

## 1. Công nghệ sử dụng

- PHP 8.3
- Laravel 11
- MySQL 5.7.44
- Docker và Docker Compose
- HTML, CSS, JavaScript
- GitHub

## 2. Cài đặt dự án

Yêu cầu: Đã cài Git, Docker Desktop và VS Code.

Clone dự án:

```bash
git clone https://github.com/KimQuyen123/Web_DuLich.git
cd Web_DuLich
```

Mở thư mục dự án bằng VS Code.

Tạo file cấu hình môi trường trong PowerShell:

```powershell
Copy-Item .env.example .env
```

Mở file `.env` và tự đặt mật khẩu cho `DB_PASSWORD` và `MYSQL_ROOT_PASSWORD`.

Khởi động Docker Desktop, sau đó chạy lần lượt:

```bash
docker compose build app
docker compose run --rm --no-deps app composer install
docker compose run --rm --no-deps app php artisan key:generate
docker compose up -d
```

Truy cập website: http://localhost:8003

## 3. Database

- Tên database: `web_dulich`
- Phiên bản thiết kế: V4
- 20 bảng, 37 trigger, 15 stored procedure, 25 khóa ngoại.

Các file database:

- `database/TravelBooking.sql`: Cấu trúc database.
- `database/kiemtra_dulieu.sql`: Truy vấn kiểm tra dữ liệu.
- `database/README_Laravel.md`: Quy tắc lập trình và xử lý nghiệp vụ.

Database được tự động khởi tạo khi Docker Compose tạo volume mới lần đầu tiên.

Không chạy `php artisan migrate` hoặc `php artisan migrate:fresh` khi chưa thống nhất với nhóm.

## 4. Các lệnh sử dụng hằng ngày

Khởi động dự án:

```bash
docker compose up -d
```

Kiểm tra container:

```bash
docker compose ps
```

Dừng dự án:

```bash
docker compose stop
```

Xóa cache cấu hình:

```bash
docker compose exec app php artisan config:clear
```

## 5. Quy định làm việc nhóm

- Mỗi thành viên làm việc trên branch riêng.
- Không chỉnh sửa database chung khi chưa thống nhất.
- Không push trực tiếp lên main.
- Không đưa `.env`, `vendor` và `node_modules` lên GitHub.
- Không chạy `docker compose down -v` vì sẽ xóa dữ liệu MySQL.