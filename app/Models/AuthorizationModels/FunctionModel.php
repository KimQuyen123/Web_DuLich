<?php
namespace App\Models\AuthorizationModels;

use Illuminate\Database\Eloquent\Model;
use App\Models\AuthorizationModels\RoleModel;

/**
 * Function Model
 * 
 * @author: Nguyen Minh Nhut
 */
class FunctionModel extends Model
{
    protected $fillable = ['FunctionName', 'FunctionDescription'];

    // Mối quan hệ giữa Function và Roles
    public function roles()
    {
        return $this->belongsToMany(RoleModel::class, 'RoleFunctions');
    }
}
