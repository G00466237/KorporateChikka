<?php
session_start();
require_once "db.php";
require_once "cartHelper.php";
header("Content-Type: application/json");
$id = filter_input(INPUT_POST, "variant_id", FILTER_VALIDATE_INT);
$quantity = filter_input(INPUT_POST, "quantity", FILTER_VALIDATE_INT);
if ($_SERVER["REQUEST_METHOD"] !== "POST" || !$id || $id < 1 || !$quantity || $quantity < 1) {
    echo json_encode(["status" => "error", "message" => "Select a size and quantity."]);
    exit;
}
$stmt = $conn->prepare("SELECT stock FROM product_variants WHERE id = ?");
$stmt->bind_param("i", $id);
$stmt->execute();
$variant = $stmt->get_result()->fetch_assoc();
$current = $_SESSION["variant_cart"][$id] ?? 0;
if (!$variant || $quantity > (int)$variant["stock"] - $current) {
    echo json_encode(["status" => "error", "message" => "Not enough stock for this selection."]);
    exit;
}
$_SESSION["variant_cart"][$id] = $current + $quantity;
echo json_encode(["status" => "success", "count" => getCartCount()]);
