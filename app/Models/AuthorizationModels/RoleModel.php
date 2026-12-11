<?php
namespace App\Models\AuthorizationModels;

use Illuminate\Database\Eloquent\Model;
use App\Models\AuthorizationModels\FunctionModel;
use App\Models\AuthorizationModels\PermissionModel;
use App\Models\User;

/**
 * Role Model 
 * 
 * @autho: Role Model
 */
class RoleModel extends Model
{
    protected $fillable = ['RoleName'];

    // Mối quan hệ giữa Role và Permissions
    public function permissions()
    {
        return $this->belongsToMany(PermissionModel::class, 'RolePermissions');
    }

    // Mối quan hệ giữa Role và Functions
    public function functions()
    {
        return $this->belongsToMany(FunctionModel::class, 'RoleFunctions');
    }

    // Mối quan hệ users
    public function users()
    {
        return $this->belongsToMany(User::class, 'UserRoles');
    }
}

