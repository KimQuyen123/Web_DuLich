<?php
namespace App\Models\AuthorizationModels;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use App\Models\AuthorizationModels\RoleModel;

class UserRole extends Model
{
    protected $table = 'UserRoles'; // Tên bảng

    // Mối quan hệ với bảng User
    public function user()
    {
        return $this->belongsTo(User::class, 'UserID');
    }

    // Mối quan hệ với bảng Role
    public function role()
    {
        return $this->belongsTo(RoleModel::class, 'RoleID');
    }
}
