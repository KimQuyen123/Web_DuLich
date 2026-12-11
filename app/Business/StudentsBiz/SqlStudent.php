<?php

namespace App\Business\StudentsBiz;

use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * Sql Student Business
 * 
 */
class SqlStudent
{
    // Get All Students
    public function getAllStudents()
    {
        // Query
        $query =
            " SELECT *" .
            " FROM SinhVien";

        // Thực thi câu lệnh SQL và trả về kết quả
        $students = DB::select($query);

        return $students;
    }

    /**
     * Add Student
     */
    public function addStudent(Request $request): bool
    {
        try {
            $data = $request->all();

            // Tạo câu lệnh SQL INSERT
            $query = "INSERT INTO 
                        SinhVien (HoTen, GioiTinh, NgaySinh, LopHoc, DiaChi, DiemTrungBinh)
                     VALUES (:HoTen, :GioiTinh, :NgaySinh, :LopHoc, :DiaChi, :DiemTrungBinh)";

            // Thực thi câu lệnh SQL
            DB::insert($query, [
                'HoTen' => $data['HoTen'],
                'GioiTinh' => $data['GioiTinh'],
                'NgaySinh' => $data['NgaySinh'],
                'LopHoc' => $data['LopHoc'],
                'DiaChi' => $data['DiaChi'],
                'DiemTrungBinh' => 0
            ]);
        
        } catch (Exception $e) {
            return false;
        }
        
        // Trả về phản hồi JSON
        return true;
    }
}
