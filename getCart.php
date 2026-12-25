
<?php
session_start();

require_once "db.php";
require_once "cartHelper.php";

header("Content-Type: text/html; charset=UTF-8");
header("Cache-Control: no-store");



try {

    $cart = getCartData($conn);

} catch (Throwable $error) {

    echo "<p>Some items are currently unavailable.</p>";
    exit;
}

if (empty($cart["products"]) && empty($cart["bundles"])) {
    echo "<div class='bag-empty'><h3>Your bag is empty.</h3><p>Discover pieces for your next chapter.</p><button type='button' class='bag-continue'>Continue shopping</button></div>";
    exit;
}

echo "<p class='bag-count'>" . getCartCount() . " items in your bag</p><div class='bag-items'>";
foreach ($cart["products"] as $product) {

    $id = (int) $product["variant_id"];
    $colour = htmlspecialchars($product["colour"], ENT_QUOTES, "UTF-8");
    $size = htmlspecialchars($product["size"], ENT_QUOTES, "UTF-8");
    $availability = $product["quantity"] <= $product["stock"] ? "In stock" : "Insufficient stock";
    $name = htmlspecialchars($product["name"], ENT_QUOTES, "UTF-8");
    $image = htmlspecialchars($product["image_url"], ENT_QUOTES, "UTF-8");
    $quantity = $product["quantity"];
    $subtotal = number_format($product["subtotal"], 2);

    echo "
        <div class='cart-item premium-cart-item'>

            <img src='$image' alt='$name'>

            <div class='cart-item-details'>
                <div class='bag-item-heading'><h3>$name</h3><strong>€$subtotal</strong></div>
                <p>$colour · Size $size</p>
                <p class='bag-stock'>$availability</p>
                <div class='bag-item-actions'><div class='bag-quantity'><button type='button' class='bag-adjust' data-id='$id' data-delta='-1' " . ($quantity <= 1 ? "disabled" : "") . ">−</button><span>$quantity</span><button type='button' class='bag-adjust' data-id='$id' data-delta='1' " . ($quantity >= $product["stock"] ? "disabled" : "") . ">+</button></div>

                <button class='remove-item' data-id='$id'>
                    Remove
                </button></div>
            </div>

        </div>
    ";
}

foreach ($cart["bundles"] as $bundle) {

    $id = htmlspecialchars($bundle["cart_key"], ENT_QUOTES, "UTF-8");
    $pieces = "";
    foreach ($bundle["pieces"] as $piece) {
        $label = htmlspecialchars($piece["name"] . " · " . $piece["colour"] . " · Size " . $piece["size"], ENT_QUOTES, "UTF-8");
        $pieces .= "<p>$label</p>";
    }
    $name = htmlspecialchars($bundle["bundle_name"], ENT_QUOTES, "UTF-8");
    $image = htmlspecialchars($bundle["image_url"], ENT_QUOTES, "UTF-8");
    $quantity = $bundle["quantity"];

    $original = number_format(
        $bundle["original_price"] * $quantity, 2
    );

    $subtotal = number_format($bundle["subtotal"], 2);
    $savings = number_format($bundle["savings"], 2);

    echo "
        <div class='cart-item premium-cart-item'>

            <img src='$image' alt='$name'>

            <div class='cart-item-details'>

                <p class='eyebrow'>SHOP THE LOOK</p>
                <h3>$name</h3>
                $pieces
                <p>Quantity: $quantity</p>

                <p>
                    <del>€$original</del>
                    <strong>€$subtotal</strong>
                </p>

                <p class='bundle-savings'>
                    You save €$savings
                </p>

                <button class='remove-bundle' data-id='$id'>
                    Remove
                </button>

            </div>

        </div>
    ";
}

echo "</div><div class='bag-summary'>";
if ($cart["savings"] > 0) {

    echo "<p class='bundle-savings'>Total savings: €"
        . number_format($cart["savings"], 2)
        . "</p>";
}

echo "<div class='bag-total'><span>Subtotal</span><strong>€" . number_format($cart["total"], 2) . "</strong></div><p class='bag-delivery'>Complimentary delivery within Ireland.</p>";

if (!isset($_SESSION["user_id"])) {
    echo "<button type='button' id='bag-sign-in'>Sign in to checkout</button>";
} else {
    echo "<button type='button' id='checkout-button'>Proceed to checkout</button>";
}
echo "<p id='checkout-message' role='status'></p><button type='button' class='bag-continue'>Continue shopping</button></div>";

$conn->close();
?>
