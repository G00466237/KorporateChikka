
<?php
session_start();

require_once "db.php";

header("Content-Type: application/json");
header("Cache-Control: no-store");

$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);

if (!$id || $id < 1) {
    echo json_encode(["status" => "error"]);
    exit;
}

$stmt = $conn->prepare(
    "SELECT * FROM products WHERE id = ?"
);

$stmt->bind_param("i", $id);
$stmt->execute();

$product = $stmt->get_result()->fetch_assoc();

$stmt->close();

if (!$product) {
    echo json_encode(["status" => "error"]);
    exit;
}

if (($_COOKIE["kc_preferences"] ?? "") === "all") {

    $recent = $_SESSION["recently_viewed"] ?? [];

    $recent = array_values(array_filter(
        $recent,
        function ($productId) use ($id) {
            return (int) $productId !== $id;
        }
    ));

    array_unshift($recent, $id);

    $_SESSION["recently_viewed"] = array_slice($recent, 0, 6);

}

$stmt = $conn->prepare(
    "SELECT id, name, price, image_url
     FROM products
     WHERE id != ?
     ORDER BY
        (filter_tag = ?) DESC,
        (category != ?) DESC,
        id ASC
     LIMIT 3"
);

$stmt->bind_param(
    "iss",
    $id,
    $product["filter_tag"],
    $product["category"]
);

$stmt->execute();

$recommendations = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

$stmt->close();


$stmt = $conn->prepare(
    "SELECT id, colour, colour_hex, size, stock, image_url
     FROM product_variants
     WHERE product_id = ?
     ORDER BY id ASC"
);

$stmt->bind_param("i", $id);
$stmt->execute();

$variants = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

$stmt->close();

$stmt = $conn->prepare("SELECT image_url FROM product_images WHERE product_id = ? ORDER BY sort_order ASC");
$stmt->bind_param("i", $id);
$stmt->execute();
$images = array_column($stmt->get_result()->fetch_all(MYSQLI_ASSOC), "image_url");
$stmt->close();

$colourFamily = [];
if (!empty($product["colour_family"])) {
    $stmt = $conn->prepare("SELECT p.id, v.colour, v.colour_hex FROM products p JOIN product_variants v ON v.product_id=p.id WHERE p.colour_family=? GROUP BY p.id, v.colour, v.colour_hex ORDER BY p.id");
    $stmt->bind_param("s", $product["colour_family"]);
    $stmt->execute();
    $colourFamily = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
    $stmt->close();
}

echo json_encode([
    "colour_family" => $colourFamily,
    "images" => $images,
    "status" => "success",
    "product" => $product,
    "recommendations" => $recommendations,
    "variants" => $variants
]);


$conn->close();
?>
