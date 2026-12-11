<?php
namespace App\Http\Controllers\SinhVien;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Auth;
use App\Business\StudentsBiz\StudentsBusiness;
use App\Business\PermissionBiz\PersmissionBusiness;
use Illuminate\Http\Request;

/**
 * Sinh Vien Controller
 * 
 * @auth: Nguyen Minh Nhut
 */
class SinhVienController extends Controller
{
    /** Student Business */
    protected StudentsBusiness $studentsBiz;

    /** Permission Business */
    protected PersmissionBusiness $permissionBiz;

    /**
     * Contructor
     */
    public function __construct()
    {
        $this->studentsBiz = new StudentsBusiness();
        $this->permissionBiz = new PersmissionBusiness();
    }
    
    /**
     * Get Info Student
     * 
     */
    public function getInfoStudent()
    {
        try {
            // Kiểm tra quyền của người dùng
            $user = Auth::user();
            $userId = $user->id;
            $pageName = "View Student Data";
    
            // Truy vấn kiểm tra quyền
            $permission = $this->permissionBiz->getPermission($pageName, $userId);
        
            if ($permission) {
                // Người dùng có quyền "Student Info", trả về thông tin sinh viên
                $students = $this->studentsBiz->getAllStudents();
                return response()->json($students);
            } else {
                // Người dùng không có quyền truy cập thông tin sinh viên
                return response()->json([
                    'message' => 'Bạn không có quyền truy cập thông tin sinh viên.'
                ], 403);  // 403 Forbidden
            }
            
        } catch (\Exception $e) {
            // Xử lý lỗi nếu có
            return response()->json([
                'message' => 'Đã xảy ra lỗi',
                'error' => $e->getMessage()
            ], 500);  // 500 Internal Server Error
        }
    }

    /**
     * Add Student
     * 
     * 
     */
    public function addStudent(Request $request) 
    {
        try {
            // Kiểm tra quyền của người dùng
            $user = Auth::user();
            $userId = $user->id;
            $pageName = 1;
    
            // Truy vấn kiểm tra quyền
            $permission = $this->permissionBiz->getPermission($pageName, $userId);
        
            if ($permission) {
                $resultAdd = $this->studentsBiz->addStudent($request);
                if ($resultAdd) {
                    return response()->json([
                        'message' => 'Thêm sinh viên thành công.'
                    ], 201);
                } else {
                    return response()->json([
                        'message' => 'Thêm sinh viên thất bại.'
                    ], 400);
                }
            } else {
                return response()->json([
                    'message' => 'Bạn không có quyền thêm sinh viên.'
                ], 403);  // 403 Forbidden
            }
            
        } catch (\Exception $e) {
            // Xử lý lỗi nếu có
            return response()->json([
                'message' => 'Đã xảy ra lỗi',
                'error' => $e->getMessage()
            ], 500);  // 500 Internal Server Error
        }
    }

    //=========================================
    // Private function
    //=========================================
    /**
     * Validate Add Data
     */
    private function validateData(Request $request)
    {
        return $request->validate([
            'HoTen' => 'required|string|max:255',
            'GioiTinh' => 'required|in:Nam,Nu',
            'NgaySinh' => 'required|date',
            'LopHoc' => 'required|string|max:100',
            'DiaChi' => 'required|string|max:255',
            'DiemTrungBinh' => 'required|numeric|min:0|max:10',
        ]);
    }
}
