<?php
namespace App\Business\StudentsBiz;

use App\Business\StudentsBiz\SqlStudent;
use Exception;
use Illuminate\Http\Request;

/**
 * Students Business
 * 
 * @auth Nguyen Minh Nhut
 */
class StudentsBusiness
{
    protected SqlStudent $sqlStudent;

    public function __construct()
    {
        $this->sqlStudent = new SqlStudent();
    }

    /**
     * Get All Students
     */
    public function getAllStudents(): array
    {
        try {
            $result = $this->sqlStudent->getAllStudents();
        } catch (Exception $e) {
        
        }

        return $result;
    }

    /**
     * add Student Function
     */
    public function addStudent(Request $request): bool
    {
        try {
            $result = $this->sqlStudent->addStudent($request);
        } catch (Exception $e) {
        
        }

        return $result;
    }
}