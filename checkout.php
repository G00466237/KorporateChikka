
<?php
session_start();

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

require_once "db.php";
require_once "cartHelper.php";

header("Content-Type: application/json");

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode([
        "status" => "error",
        "message" => "Invalid request."
    ]);
    exit;
}

if (!isset($_SESSION["user_id"])) {
    echo json_encode([
        "status" => "error",
        "message" => "Please sign in before checking out."
    ]);
    exit;
}

if (getCartCount() === 0) {
    echo json_encode([
        "status" => "error",
        "message" => "Your shopping bag is empty."
    ]);
    exit;
}

$token = $_POST["checkout_token"] ?? null;
if (!is_string($token) || empty($_SESSION["checkout_token"]) || !hash_equals($_SESSION["checkout_token"], $token)) {
    echo json_encode(["status" => "error", "message" => "Please reopen your bag and try again."]);
    exit;
}

$details = [];
foreach (["full_name" => 100, "email" => 191, "address" => 200, "city" => 100, "eircode" => 8, "payment" => 20] as $field => $limit) {
    $value = $_POST[$field] ?? null;
    if (!is_string($value) || trim($value) === "" || strlen(trim($value)) > $limit) {
        echo json_encode(["status" => "error", "message" => "Please complete all delivery and payment fields correctly."]);
        exit;
    }
    $details[$field] = trim($value);
}
$details["eircode"] = strtoupper(str_replace(" ", "", $details["eircode"]));
if (!filter_var($details["email"], FILTER_VALIDATE_EMAIL) ||
    !preg_match('/^(?:[AC-FHKNPRTV-Y][0-9]{2}|D6W)[0-9AC-FHKNPRTV-Y]{4}$/D', $details["eircode"]) ||
    !in_array($details["payment"], ["card", "delivery"], true)) {
    echo json_encode(["status" => "error", "message" => "Please check your email, Eircode and payment method."]);
    exit;
}

$userId = (int) $_SESSION["user_id"];

try {

    $conn->begin_transaction();

    $cart = getCartData($conn);
    $total = $cart["total"];

    $stockStmt = $conn->prepare("UPDATE product_variants SET stock = stock - ? WHERE id = ? AND stock >= ?");
    foreach (cartStockRequirements($cart) as $vid => $quantity) {
        $stockStmt->bind_param("iii", $quantity, $vid, $quantity);
        $stockStmt->execute();
        if ($stockStmt->affected_rows !== 1) throw new DomainException("An item no longer has enough stock. Please review your bag.");
    }
    $stockStmt->close();

    $stmt = $conn->prepare(
        "INSERT INTO orders (user_id, total_price)
         VALUES (?, ?)"
    );

    $stmt->bind_param("id", $userId, $total);
    $stmt->execute();

    $orderId = $conn->insert_id;

    $stmt->close();

    $stmt = $conn->prepare(
        "INSERT INTO order_items
         (order_id, product_id, quantity, price, variant_id, colour, size)
         VALUES (?, ?, ?, ?, ?, ?, ?)"
    );

    foreach ($cart["products"] as $product) {

        $stmt->bind_param(
            "iiidiss",
            $orderId,
            $product["id"],
            $product["quantity"],
            $product["price"],
            $product["variant_id"],
            $product["colour"],
            $product["size"]
        );

        $stmt->execute();
    }

    $stmt->close();

    $stmt = $conn->prepare(
        "INSERT INTO order_bundles
         (order_id, bundle_id, bundle_name, quantity, price)
         VALUES (?, ?, ?, ?, ?)"
    );

    $pieceStmt = $conn->prepare("INSERT INTO order_bundle_pieces (order_bundle_id, product_name, colour, size, quantity) VALUES (?, ?, ?, ?, ?)");
    foreach ($cart["bundles"] as $bundle) {

        $stmt->bind_param(
            "iisid",
            $orderId,
            $bundle["id"],
            $bundle["bundle_name"],
            $bundle["quantity"],
            $bundle["discount_price"]
        );

        $stmt->execute();
        $orderBundleId = $conn->insert_id;
        foreach ($bundle["pieces"] as $piece) {
            $quantity = $piece["quantity"] * $bundle["quantity"];
            $pieceStmt->bind_param("isssi", $orderBundleId, $piece["name"], $piece["colour"], $piece["size"], $quantity);
            $pieceStmt->execute();
        }

    }

    $stmt->close();

    $pieceStmt->close();
    $conn->commit();

    $_SESSION["checkout_details"] = $details;
    $_SESSION["checkout_details"]["order_id"] = $orderId;
    $_SESSION["checkout_details"]["user_id"] = $userId;
    unset($_SESSION["checkout_token"]);

    $_SESSION["variant_cart"] = [];
    $_SESSION["bundle_cart"] = [];

    echo json_encode([
        "status" => "success",
        "message" => "Order placed successfully!",
        "order_id" => $orderId,
        "total" => number_format($total, 2, ".", ""),
        "count" => 0
    ]);

} catch (Throwable $error) {

    $conn->rollback();

    error_log($error->getMessage());

    echo json_encode([
        "status" => "error",
        "message" => $error instanceof DomainException ? $error->getMessage() : "Unable to complete your order."
    ]);
}

$conn->close();
?>
