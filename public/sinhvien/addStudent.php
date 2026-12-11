<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh sách Sinh viên</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        table, th, td {
            border: 1px solid black;
        }
        th, td {
            padding: 10px;
            text-align: left;
        }
        th {
            background-color: #f2f2f2;
        }
    </style>
    <script src="sinhvien.js" defer></script>
</head>
<body>
    <h1>Danh sách Sinh viên</h1>
    <form id="add-student-form">
        <h2>Thêm sinh viên</h2>
        <label for="HoTen">Họ Tên:</label>
        <input type="text" id="HoTen" name="HoTen" required><br>

        <label for="GioiTinh">Giới Tính:</label>
        <select id="GioiTinh" name="GioiTinh" required>
            <option value="Nam">Nam</option>
            <option value="Nu">Nữ</option>
        </select><br>

        <label for="NgaySinh">Ngày Sinh:</label>
        <input type="date" id="NgaySinh" name="NgaySinh" required><br>

        <label for="LopHoc">Lớp Học:</label>
        <input type="text" id="LopHoc" name="LopHoc" required><br>

        <label for="DiaChi">Địa Chỉ:</label>
        <input type="text" id="DiaChi" name="DiaChi" required><br>

        <label for="DiemTrungBinh">Điểm Trung Bình:</label>
        <input type="number" step="0.01" id="DiemTrungBinh" name="DiemTrungBinh" required><br>

        <button type="submit">Thêm Sinh Viên</button>
    </form>

    <table>
        <thead>
            <tr>
                <th>Mã Sinh Viên</th>
                <th>Họ Tên</th>
                <th>Giới Tính</th>
                <th>Ngày Sinh</th>
                <th>Lớp Học</th>
                <th>Địa Chỉ</th>
                <th>Điểm Trung Bình</th>
            </tr>
        </thead>
        <tbody id="sinhvien-table-body">
            <!-- Nội dung sẽ được thêm bởi JavaScript -->
        </tbody>
    </table>
</body>
</html>