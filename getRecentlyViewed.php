
<?php
session_start();

require_once "db.php";

header("Content-Type: application/json");
header("Cache-Control: no-store");

$recent = ($_COOKIE["kc_preferences"] ?? "") === "all"
    ? ($_SESSION["recently_viewed"] ?? [])
    : [];
$products = [];

$stmt = $conn->prepare(
    "SELECT id, name, price, image_url
     FROM products WHERE id = ?"
);

foreach ($recent as $id) {

    $id = (int) $id;

    $stmt->bind_param("i", $id);
    $stmt->execute();

    $product = $stmt->get_result()->fetch_assoc();

    if ($product) {
        $products[] = $product;
    }
}

echo json_encode([
    "status" => "success",
    "products" => $products
]);

$stmt->close();
$conn->close();
?>
