<?php
session_start();
require_once "db.php";

header("Content-Type: text/html; charset=UTF-8");

$cart = $_SESSION["cart"] ?? [];
$total = 0;

echo "<h2>Your Shopping Bag</h2>";

if (empty($cart)) {
    echo "<p>Your bag is empty.</p>";
    exit;
}

$stmt = $conn->prepare(
    "SELECT name, price FROM products WHERE id = ?"
);

foreach ($cart as $id => $quantity) {

    $stmt->bind_param("i", $id);
    $stmt->execute();

    $result = $stmt->get_result();
    $product = $result->fetch_assoc();

    if ($product) {

        $name = htmlspecialchars($product["name"]);
        $subtotal = $product["price"] * $quantity;
        $total += $subtotal;

        echo "<div class='cart-item'>";
        echo "<h3>$name</h3>";
        echo "<p>Quantity: $quantity</p>";
        echo "<p>€" . number_format($subtotal, 2) . "</p>";
        echo "<button class='remove-item' data-id='$id'>Remove</button>";
        echo "</div>";
    }
}

echo "<h3>Total: €" . number_format($total, 2) . "</h3>";

$stmt->close();
?>