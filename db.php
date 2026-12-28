<?php
$isMac = PHP_OS_FAMILY === "Darwin";

$host = "127.0.0.1";
$port = $isMac ? 8889 : 3306;
$username = "root";
$password = $isMac ? "root" : "";
$database = "korporatechikka";


$conn = new mysqli(
    $host,
    $username,
    $password,
    $database,
    $port
);

if ($conn->connect_error) {
    die("Database connection failed.");
}

$conn->set_charset("utf8mb4");