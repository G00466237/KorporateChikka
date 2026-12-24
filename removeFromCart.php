<?php
session_start();

require_once "cartHelper.php";

header("Content-Type: application/json");

$id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);

if (!$id || $id < 1) {
    echo json_encode(["status" => "error"]);
    exit;
}

unset($_SESSION["variant_cart"][$id]);

echo json_encode([
    "status" => "success",
    "count" => getCartCount()
]);