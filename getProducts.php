
<?php

require_once "db.php";

header("Content-Type: application/json");

$tag = $_GET["tag"] ?? "All";
$search = $_GET["search"] ?? "";

$searchTerm = "%" . $search . "%";

$sql = "SELECT * FROM products
        WHERE (filter_tag = ? OR ? = 'All')
        AND name LIKE ?
        ORDER BY id";

$stmt = $conn->prepare($sql);

$stmt->bind_param("sss", $tag, $tag, $searchTerm);

$stmt->execute();

$result = $stmt->get_result();

$html = "";
$count = 0;

while ($product = $result->fetch_assoc()) {

    $name = htmlspecialchars($product["name"]);
    $category = htmlspecialchars($product["category"]);
    $image = htmlspecialchars($product["image_url"]);
    $price = number_format($product["price"], 2);
     $id = (int) $product["id"];
    $html .= "
        <article class='product-card'>
        <div class='product-image view-product' data-id='$id'>
    <img src='$image' alt='$name'>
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
