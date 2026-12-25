<?php
session_start();
require_once "db.php";
require_once "cartHelper.php";
header("Content-Type: application/json");
$id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);
$delta = filter_input(INPUT_POST, "delta", FILTER_VALIDATE_INT);
$current = $_SESSION["variant_cart"][$id] ?? 0;
if ($_SERVER["REQUEST_METHOD"] !== "POST" || !$id || !in_array($delta, [-1, 1], true) || $current < 1) {
    echo json_encode(["status" => "error", "message" => "Invalid selection."]); exit;
}
$stmt = $conn->prepare("SELECT stock FROM product_variants WHERE id = ?");
$stmt->bind_param("i", $id);
$stmt->execute();
$row = $stmt->get_result()->fetch_assoc();
$next = $current + $delta;
if (!$row || $next < 1 || ($delta > 0 && $next > (int)$row["stock"])) {
    echo json_encode(["status" => "error", "message" => "Quantity unavailable."]); exit;
}
$_SESSION["variant_cart"][$id] = $next;
echo json_encode(["status" => "success", "count" => getCartCount()]);
