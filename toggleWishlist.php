
<?php
session_start();
require_once "db.php";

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
        "status" => "login_required",
        "message" => "Sign in to save your favourite pieces."
    ]);
    exit;
}

$userId = (int) $_SESSION["user_id"];
$productId = filter_input(INPUT_POST, "id", FILTER_VALIDATE_INT);

if (!$productId || $productId < 1) {
    echo json_encode([
        "status" => "error",
        "message" => "Invalid product."
    ]);
    exit;
}

$stmt = $conn->prepare(
    "SELECT id FROM products WHERE id = ?"
);

$stmt->bind_param("i", $productId);
$stmt->execute();

if ($stmt->get_result()->num_rows === 0) {
    echo json_encode([
        "status" => "error",
        "message" => "Product unavailable."
    ]);
    exit;
}

$stmt->close();

$stmt = $conn->prepare(
    "SELECT id FROM wishlist
     WHERE user_id = ? AND product_id = ?"
);

$stmt->bind_param("ii", $userId, $productId);
$stmt->execute();

$exists = $stmt->get_result()->num_rows > 0;
$stmt->close();

if ($exists) {

    $stmt = $conn->prepare(
        "DELETE FROM wishlist
         WHERE user_id = ? AND product_id = ?"
    );

    $saved = false;

} else {

    $stmt = $conn->prepare(
        "INSERT INTO wishlist (user_id, product_id)
         VALUES (?, ?)"
    );

    $saved = true;
}

$stmt->bind_param("ii", $userId, $productId);

if ($stmt->execute()) {

    echo json_encode([
        "status" => "success",
        "saved" => $saved
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Unable to update saved pieces."
    ]);
}

$stmt->close();
$conn->close();
?>
