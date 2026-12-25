
<?php
session_start();

require_once "db.php";

header("Content-Type: text/html; charset=UTF-8");
header("Cache-Control: no-store");

if (!isset($_SESSION["user_id"])) {
    http_response_code(401);
    echo "<p>Please sign in to view your orders.</p>";
    exit;
}

$userId = (int) $_SESSION["user_id"];

$stmt = $conn->prepare(
    "SELECT id, total_price, order_date
     FROM orders
     WHERE user_id = ?
     ORDER BY order_date DESC, id DESC"
);

$stmt->bind_param("i", $userId);
$stmt->execute();

$orders = $stmt->get_result();

echo "<h2>My Orders</h2>";

if ($orders->num_rows === 0) {
    echo "<p class='account-empty'>You haven't placed any orders yet.</p>";
    $stmt->close();
    $conn->close();
    exit;
}

$itemStmt = $conn->prepare(
    "SELECT products.name,
            COALESCE(NULLIF(product_variants.image_url, ''),
                     products.image_url) AS image_url,
            order_items.quantity,
            order_items.price,
            order_items.colour,
            order_items.size
     FROM order_items
     JOIN products
        ON order_items.product_id = products.id
     LEFT JOIN product_variants
        ON order_items.variant_id = product_variants.id
        AND product_variants.product_id = products.id
     WHERE order_items.order_id = ?"
);

$bundleStmt = $conn->prepare(
    "SELECT order_bundles.bundle_name,
            order_bundles.quantity,
            order_bundles.price,
            bundles.image_url
     FROM order_bundles
     JOIN bundles
        ON order_bundles.bundle_id = bundles.id
     WHERE order_bundles.order_id = ?"
);

while ($order = $orders->fetch_assoc()) {

    $orderId = (int) $order["id"];
    $date = date("d M Y", strtotime($order["order_date"]));
    $total = number_format($order["total_price"], 2);

    echo "<article class='order-card'>";

    echo "<div class='order-header'>";
    echo "<h3>Order #$orderId</h3>";
    echo "<span class='order-status'>Placed</span>";
    echo "</div>";

    echo "<p class='order-date'>$date</p>";

    $itemStmt->bind_param("i", $orderId);
    $itemStmt->execute();

    $items = $itemStmt->get_result();

    while ($item = $items->fetch_assoc()) {

        $name = htmlspecialchars(
            $item["name"], ENT_QUOTES, "UTF-8"
        );

        $image = htmlspecialchars(
            $item["image_url"] ?? "", ENT_QUOTES, "UTF-8"
        );

        $colour = htmlspecialchars(
            $item["colour"] ?? "", ENT_QUOTES, "UTF-8"
        );

        $size = htmlspecialchars(
            $item["size"] ?? "", ENT_QUOTES, "UTF-8"
        );

        $quantity = (int) $item["quantity"];

        $price = number_format($item["price"], 2);

        $subtotal = number_format(
            $item["price"] * $quantity, 2
        );

        echo "<div class='order-item'>";
        echo "<img src='$image' alt='$name'>";
        echo "<div>";
        echo "<h4>$name</h4>";

        if ($colour !== "" && $size !== "") {
            echo "<p class='order-variant'>
                    $colour · Size $size
                  </p>";
        }

        echo "<p>Quantity: $quantity</p>";
        echo "<p>€$price each</p>";
        echo "<p><strong>€$subtotal</strong></p>";
        echo "</div>";
        echo "</div>";
    }

    $bundleStmt->bind_param("i", $orderId);
    $bundleStmt->execute();

    $purchasedBundles = $bundleStmt->get_result();

    while ($bundle = $purchasedBundles->fetch_assoc()) {

        $name = htmlspecialchars(
            $bundle["bundle_name"], ENT_QUOTES, "UTF-8"
        );

        $image = htmlspecialchars(
            $bundle["image_url"] ?? "", ENT_QUOTES, "UTF-8"
        );

        $quantity = (int) $bundle["quantity"];

        $price = number_format($bundle["price"], 2);

        $subtotal = number_format(
            $bundle["price"] * $quantity, 2
        );

        echo "
            <div class='order-item'>

                <img src='$image' alt='$name'>

                <div>
                    <p class='eyebrow'>SHOP THE LOOK</p>
                    <h4>$name</h4>
                    <p>Quantity: $quantity</p>
                    <p>€$price each</p>
                    <p><strong>€$subtotal</strong></p>
                </div>

            </div>
        ";
    }

    echo "<div class='order-total'>";
    echo "<span>Order total</span>";
    echo "<strong>€$total</strong>";
    echo "</div>";

    echo "</article>";
}

$bundleStmt->close();
$itemStmt->close();
$stmt->close();
$conn->close();
?>
