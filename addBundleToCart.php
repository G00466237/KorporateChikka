<?php
session_start();
require_once "db.php";
require_once "cartHelper.php";
header("Content-Type: application/json");
$key = null;
try {
    if ($_SERVER["REQUEST_METHOD"] !== "POST") throw new DomainException("Invalid request.");
    $id = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);
    $selected = json_decode($_POST["variants"] ?? "", true);
    if (!$id || $id < 1 || !is_array($selected)) throw new DomainException("Select every piece first.");
    getCartCount();
    $key = bin2hex(random_bytes(12));
    $_SESSION["bundle_cart"][$key] = ["id" => $id, "variants" => $selected];
    $cart = getCartData($conn);
    $stmt = $conn->prepare("SELECT stock FROM product_variants WHERE id = ?");
    foreach (cartStockRequirements($cart) as $vid => $quantity) {
        $stmt->bind_param("i", $vid);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        if (!$row || $row["stock"] < $quantity) throw new DomainException("Not enough stock for this selection and the items already in your bag.");
    }
    echo json_encode(["status" => "success", "count" => getCartCount()]);
} catch (Throwable $error) {
    if ($key !== null) unset($_SESSION["bundle_cart"][$key]);
    echo json_encode(["status" => "error", "message" => $error instanceof DomainException ? $error->getMessage() : "Unable to add this outfit."]);
}
