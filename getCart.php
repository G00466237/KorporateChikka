
<?php
session_start();

require_once "db.php";
require_once "cartHelper.php";

header("Content-Type: text/html; charset=UTF-8");
header("Cache-Control: no-store");

echo "<h2>Your Shopping Bag</h2>";

try {

    $cart = getCartData($conn);

} catch (Throwable $error) {

    echo "<p>Some items are currently unavailable.</p>";
    exit;
}

if (empty($cart["products"]) && empty($cart["bundles"])) {
    echo "<p>Your bag is empty.</p>";
    exit;
}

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
                <h3>$name</h3>
                <p>$colour · Size $size</p>
                <p>$availability</p>
                <p>Quantity: $quantity</p>
                <p>€$subtotal</p>

                <button class='remove-item' data-id='$id'>
                    Remove
                </button>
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

if ($cart["savings"] > 0) {

    echo "<p class='bundle-savings'>Total savings: €"
        . number_format($cart["savings"], 2)
        . "</p>";
}

echo "<h3>Total: €" . number_format($cart["total"], 2) . "</h3>";

if (!isset($_SESSION["user_id"])) {
    echo "<p>Please sign in to complete your order.</p>";
} else {
    if (empty($_SESSION["checkout_token"])) {
        $_SESSION["checkout_token"] = bin2hex(random_bytes(32));
    }
    $token = htmlspecialchars($_SESSION["checkout_token"], ENT_QUOTES, "UTF-8");
    echo "<button type='button' id='checkout-button' aria-expanded='false'>Checkout</button>
    <form id='checkout-form' hidden>
        <h3>Delivery information</h3>
        <input type='hidden' name='checkout_token' value='$token'>
        <p><label>Full name <input name='full_name' autocomplete='name' required maxlength='100'></label></p>
        <p><label>Email address <input type='email' name='email' autocomplete='email' required maxlength='191'></label></p>
        <p><label>Street address <input name='address' autocomplete='street-address' required maxlength='200'></label></p>
        <p><label>Town / City <input name='city' autocomplete='address-level2' required maxlength='100'></label></p>
        <p><label>Eircode <input name='eircode' autocomplete='postal-code' required maxlength='8'></label></p>
        <p>Delivery: Ireland · Free</p>
        <fieldset><legend>Payment method</legend>
            <p><label><input type='radio' name='payment' value='card' required> Card payment (simulated)</label></p>
            <p><label><input type='radio' name='payment' value='delivery'> Cash on delivery (simulated)</label></p>
        </fieldset>
        <p>No real payment is collected.</p>
        <button type='submit'>Place Order</button>
    </form>";
}
echo "<p id='checkout-message' role='status'></p>";

$conn->close();
?>
