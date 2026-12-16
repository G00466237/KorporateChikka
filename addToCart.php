<?php

session_start();

require_once "db.php";

header("Content-Type: application/json");

$id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);

if (!$id || $id < 1) {
    echo json_encode(["status" => "error"]);
    exit;
}

$stmt = $conn->prepare("SELECT id FROM products WHERE id = ?");
$stmt->bind_param("i", $id);
$stmt->execute();

if ($stmt->get_result()->num_rows === 0) {
    echo json_encode(["status" => "error"]);
    exit;
}

if (!isset($_SESSION["cart"])) {
    $_SESSION["cart"] = [];
}

$_SESSION["cart"][$id] =
    ($_SESSION["cart"][$id] ?? 0) + 1;

echo json_encode([
    "status" => "success",
    "count" => array_sum($_SESSION["cart"])
]);