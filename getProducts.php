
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
$colourStmt = $conn->prepare("SELECT p.id, p.name, p.price, p.image_url, v.colour, v.colour_hex, w.id AS saved_id
    FROM products p JOIN product_variants v ON v.product_id = p.id
    LEFT JOIN wishlist w ON w.product_id = p.id AND w.user_id = ?
    WHERE (p.id = ? OR p.colour_family = ?) AND (p.filter_tag = ? OR ? = 'All')
    GROUP BY p.id, p.name, p.price, p.image_url, v.colour, v.colour_hex, w.id
    ORDER BY p.id, MIN(v.id)");

while ($product = $result->fetch_assoc()) {

    $name = htmlspecialchars($product["name"], ENT_QUOTES, "UTF-8");
    $image = htmlspecialchars($product["image_url"], ENT_QUOTES, "UTF-8");
    $price = number_format($product["price"], 2);
    $id = (int) $product["id"];

    $saved = $product["saved_id"] !== null;
    $heart = $saved ? "♥" : "♡";
    $savedClass = $saved ? "saved" : "";
    $pressed = $saved ? "true" : "false";

    $family = $product["colour_family"];
    $colourStmt->bind_param("iisss", $userId, $id, $family, $tag, $tag);
    $colourStmt->execute();
    $colours = $colourStmt->get_result();
    $swatches = "";
    $seen = [];
    while ($colour = $colours->fetch_assoc()) {
        $colourId = (int) $colour["id"];
        if (isset($seen[$colourId])) continue;
        $seen[$colourId] = true;
        $hex = preg_match('/^#[0-9a-fA-F]{6}$/', $colour["colour_hex"]) ? $colour["colour_hex"] : "#cccccc";
        $label = htmlspecialchars($colour["colour"], ENT_QUOTES, "UTF-8");
        $colourName = htmlspecialchars($colour["name"], ENT_QUOTES, "UTF-8");
        $colourImage = htmlspecialchars($colour["image_url"], ENT_QUOTES, "UTF-8");
        $colourPrice = number_format($colour["price"], 2);
        $colourSaved = $colour["saved_id"] !== null ? "true" : "false";
        $selected = $colourId === $id ? "true" : "false";
        $swatches .= "<button type='button' class='catalogue-swatch' style='--swatch:$hex' data-id='$colourId' data-name='$colourName' data-image='$colourImage' data-price='$colourPrice' data-saved='$colourSaved' aria-label='$label' title='$label' aria-pressed='$selected'></button>";
    }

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

            <p class='price'>€$price</p>
            <h3 class='view-product' data-id='$id'>$name</h3>

            <div class='catalogue-swatches'>$swatches</div>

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

$colourStmt->close();
$stmt->close();
$conn->close();
?>
