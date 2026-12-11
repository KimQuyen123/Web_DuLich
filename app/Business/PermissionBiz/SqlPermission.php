<?php
namespace App\Business\PermissionBiz;

use Illuminate\Support\Facades\DB;

/**
 * Sql Permission
 * 
 * @auth: Nguyen Minh Nhut
 */
class SqlPermission
{
    // Get All Students
    public function getPermission(string $permissionName, int $userId)
    {
        // Query
        $query = 
            " SELECT PermissionName".
            " FROM".
                " users".
            " INNER JOIN UserRoles".
                " ON UserRoles.UserID = users.id".
            " INNER JOIN Roles".
                " ON UserRoles.RoleID = Roles.RoleID".
                " AND Roles.ISDeleted = 0".
            " INNER JOIN RolePermissions".
                " ON RolePermissions.RoleID = Roles.RoleID".
                " AND RolePermissions.IsDeleted = 0".
            " INNER JOIN Permissions".
                " ON Permissions.PermissionID = RolePermissions.PermissionID".
                 " AND Permissions.IsDeleted = 0".
            " WHERE users.id = :userId".
                " AND users.IsDeleted = 0".
                " AND Permissions.PermissionName = :permissionName";

         // Bindings cho các tham số
        $bindings = [
            'userId' => $userId,
            'permissionName' => $permissionName,
        ];

        // Thực thi câu lệnh SQL và trả về kết quả
        $result = DB::select($query, $bindings);
        
        return $result;  
    }
}