//Function fetchSinhVien
async function fetchSinhVien() {
    const apiUrl = 'http://127.0.0.1:8000/api/sinhvien';
    const token = 'Bearer E0tCHYb0ZSYJA9ZbBLyZ46tjCjEcWmMRNNF4Q1G0a383249b';

    try {
        const response = await fetch(apiUrl, {
            method: 'GET',
            headers: {
                'Authorization': token,
                'Content-Type': 'application/json'
            }
        });

        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const data = await response.json();
        const tableBody = document.getElementById('sinhvien-table-body');

        data.forEach(sinhVien => {
            const row = document.createElement('tr');

            row.innerHTML = `
                <td>${sinhVien.MaSinhVien}</td>
                <td>${sinhVien.HoTen}</td>
                <td>${sinhVien.GioiTinh}</td>
                <td>${sinhVien.NgaySinh}</td>
                <td>${sinhVien.LopHoc}</td>
                <td>${sinhVien.DiaChi}</td>
                <td>${sinhVien.DiemTrungBinh}</td>
            `;

            tableBody.appendChild(row);
        });
    } catch (error) {
        console.error('Lỗi khi lấy dữ liệu:', error);
        alert('Không thể tải dữ liệu từ API. Vui lòng thử lại sau!');
    }
}

async function addStudent(event) {
    event.preventDefault();

    const apiUrl = 'http://127.0.0.1:8000/api/themsinhvien';
    const token = 'Bearer E0tCHYb0ZSYJA9ZbBLyZ46tjCjEcWmMRNNF4Q1G0a383249b'; // Thay YOUR_TOKEN_HERE bằng token thực tế

    const studentData = {
        HoTen: document.getElementById('HoTen').value,
        GioiTinh: document.getElementById('GioiTinh').value,
        NgaySinh: document.getElementById('NgaySinh').value,
        LopHoc: document.getElementById('LopHoc').value,
        DiaChi: document.getElementById('DiaChi').value,
        DiemTrungBinh: parseFloat(document.getElementById('DiemTrungBinh').value),
    };

    try {
        const response = await fetch(apiUrl, {
            method: 'POST',
            headers: {
                'Authorization': token,
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(studentData)
        });

        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const result = await response.json();
        alert(result.message);

        // Cập nhật danh sách sinh viên sau khi thêm thành công
        window.location.replace("http://127.0.0.1:8000/sinhvien/getAllStudent.php");
    } catch (error) {
        console.error('Lỗi khi thêm sinh viên:', error);
        alert('Không thể thêm sinh viên. Vui lòng thử lại sau!');
    }
}
 // Gọi hàm để lấy dữ liệu khi trang được tải
 fetchSinhVien();

 document.getElementById('add-student-form').addEventListener('submit', addStudent);
