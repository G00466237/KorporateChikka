
<?php

$host = "localhost:8889";
$username = "root";
$password = "root";
$database = "korporatechikka";

$conn = new mysqli($host, $username, $password, $database);

if ($conn->connect_error) {
    die("Database connection failed.");
}

$conn->set_charset("utf8mb4");

?>
