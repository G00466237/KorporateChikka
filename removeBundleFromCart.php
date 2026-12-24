<?php
session_start();

require_once "cartHelper.php";

header("Content-Type: application/json");

$id = $_POST["id"] ?? "";

if ($_SERVER["REQUEST_METHOD"] !== "POST" || !is_string($id) || !preg_match("/^[a-f0-9]{24}$/D", $id)) {
    echo json_encode([
        "status" => "error",
        "message" => "Invalid bundle ID."
    ]);
    exit;
}

unset($_SESSION["bundle_cart"][$id]);

echo json_encode([
    "status" => "success",
    "count" => getCartCount()
]);