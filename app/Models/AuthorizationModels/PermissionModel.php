<?php
namespace App\Models\AuthorizationModels;

use Illuminate\Database\Eloquent\Model;
use App\Models\AuthorizationModels\RoleModel;

/**
 * Permission Model
 * 
 * @auth: Nguyen Minh Nhut
 */
class PermissionModel extends Model
{
    protected $fillable = ['PermissionName'];

    // Mối quan hệ giữa Permission và Roles
    public function roles()
    {
        return $this->belongsToMany(RoleModel::class, 'RolePermissions');
    }
}
