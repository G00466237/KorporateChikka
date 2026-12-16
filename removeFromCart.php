<?php
session_start();

header("Content-Type: application/json");

$id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);

if (!$id || $id < 1) {
    echo json_encode(["status" => "error"]);
    exit;
}

unset($_SESSION["cart"][$id]);

echo json_encode([
    "status" => "success",
    "count" => array_sum($_SESSION["cart"] ?? [])
]);