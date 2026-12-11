<?php
namespace App\Models\SinhVienModels;

use Illuminate\Database\Eloquent\Model;

class SinhVienModel extends Model
{
    // Đặt tên bảng nếu tên bảng khác với tên model (Laravel tự động tìm bảng theo tên số nhiều)
    protected $table = 'SinhVien'; 

    // Định nghĩa các thuộc tính có thể gán giá trị (mass assignable)
    protected $fillable = [
        'HoTen',
        'GioiTinh',
        'NgaySinh',
        'LopHoc',
        'DiaChi',
        'DiemTrungBinh'
    ];

    // Nếu bạn muốn thêm các thuộc tính khác như timestamps thì cần chỉ định
    public $timestamps = false;  // Nếu bảng không có cột created_at, updated_at

    // Có thể thêm các phương thức bổ sung để xử lý các logic đặc biệt
}
