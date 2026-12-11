<?php

//Age of Students
$ageStudent = 20; //int
//Name of Students
$nameStudent = "Nguyen Minh Nhut"; //string
// Student is Leave
$isLeave = false; //boolean
// GPA of Student
$gpaStudent = 8.69; //float
// Address of Student
$address = "1060 Trường Sa"; //Null

echo $ageStudent."<br>";
echo $nameStudent."<br>";

if ($isLeave){
    echo "Sinh viên bị buộc thôi học";
} else {
    echo "Sinh viên đang học bình thường";
}

echo "<br>";

$favoriteFruit = array("Apple", "Lemon", "Banana");

echo $favoriteFruit[2];

foreach ($favoriteFruit as $fruit) {
    echo "<br>";
    echo $fruit;
}

for ($i = 0; $i < count($favoriteFruit); $i++) {
    echo "<br>";
    echo $favoriteFruit[$i];
}

if(is_null($address)) {
    echo "<br>";
    echo "Địa chỉ chưa được nhập";
}

echo "<br>";
$number1 = 1;
$numberString1 = 1;

if ($number1 === $numberString1) {
    echo "Hai số bằng nhau";
} else {
    echo "Hai số khác nhau";
}