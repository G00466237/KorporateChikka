
<?php
session_start();
require_once "db.php";

header("Content-Type: application/json");
header("Cache-Control: no-store");

$tag = $_GET["tag"] ?? "All";
$search = $_GET["search"] ?? "";
$userId = (int) ($_SESSION["user_id"] ?? 0);

$searchTerm = "%" . $search . "%";

$sort = $_GET["sort"] ?? "featured";

$sortOptions = [
    "featured" => "products.id ASC",
    "price_asc" => "products.price ASC",
    "price_desc" => "products.price DESC",
    "newest" => "products.id DESC",
    "name_asc" => "products.name ASC"
];

$orderBy = $sortOptions[$sort] ?? $sortOptions["featured"];

$sql = "SELECT products.*, wishlist.id AS saved_id
        FROM products
        LEFT JOIN wishlist
        ON products.id = wishlist.product_id
        AND wishlist.user_id = ?
        WHERE (filter_tag = ? OR ? = 'All')
        AND (name LIKE ? OR EXISTS (SELECT 1 FROM product_variants sv WHERE sv.product_id=products.id AND sv.colour LIKE ?))
        AND (products.colour_family IS NULL OR products.id = (
            SELECT MIN(p2.id) FROM products p2
            WHERE p2.colour_family=products.colour_family
            AND (p2.filter_tag = ? OR ? = 'All')
            AND (p2.name LIKE ? OR EXISTS (SELECT 1 FROM product_variants sv2 WHERE sv2.product_id=p2.id AND sv2.colour LIKE ?))
        ))
        ORDER BY $orderBy";
$stmt = $conn->prepare($sql);
$stmt->bind_param("issssssss", $userId, $tag, $tag, $searchTerm, $searchTerm, $tag, $tag, $searchTerm, $searchTerm);
$stmt->execute();

$result = $stmt->get_result();

$html = "";
$count = 0;

while ($product = $result->fetch_assoc()) {

    $name = htmlspecialchars($product["name"], ENT_QUOTES, "UTF-8");
    $category = htmlspecialchars($product["category"], ENT_QUOTES, "UTF-8");
    $image = htmlspecialchars($product["image_url"], ENT_QUOTES, "UTF-8");
    $price = number_format($product["price"], 2);
    $id = (int) $product["id"];

    $saved = $product["saved_id"] !== null;
    $heart = $saved ? "♥" : "♡";
    $savedClass = $saved ? "saved" : "";
    $pressed = $saved ? "true" : "false";

    $html .= "
        <article class='product-card'>

            <div class='product-image-wrapper'>

                <div class='product-image view-product' data-id='$id'>
                    <img src='$image' alt='$name'>
                </div>

                <button type='button'
                        class='wishlist-button $savedClass'
                        data-id='$id'
                        aria-label='Save or unsave $name'
                        aria-pressed='$pressed'>
                    $heart
                </button>

            </div>

            <p class='category'>$category</p>
            <h3 class='view-product' data-id='$id'>$name</h3>
            <p class='price'>€$price</p>

            <button class='add-to-cart' data-id='$id'>
                Add to Basket
            </button>

        </article>
    ";

    $count++;
}

if ($count === 0) {
    $html = "<p>No matching products found.</p>";
}

echo json_encode([
    "status" => "success",
    "html" => $html,
    "count" => $count
]);

$stmt->close();
$conn->close();
?>
