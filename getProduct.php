
<?php

require_once "db.php";

header("Content-Type: application/json");

$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);

if (!$id || $id < 1) {
    echo json_encode(["status" => "error"]);
    exit;
}

$sql = "SELECT * FROM products WHERE id = ?";

$stmt = $conn->prepare($sql);

$stmt->bind_param("i", $id);

$stmt->execute();

$result = $stmt->get_result();

$product = $result->fetch_assoc();

if ($product) {
    echo json_encode([
        "status" => "success",
        "product" => $product
    ]);
} else {
    echo json_encode(["status" => "error"]);
}

$stmt->close();
$conn->close();

?>
