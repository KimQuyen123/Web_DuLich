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
    <img src="../../resources//458646787-1658214511418381-58985.webp"/>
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
