
<?php
require_once "db.php";

header("Content-Type: text/html; charset=UTF-8");

$result = $conn->query(
    "SELECT bundles.* FROM bundles
     ORDER BY bundles.id"
);

$stmt = $conn->prepare(
    "SELECT products.*, bundle_items.quantity
     FROM bundle_items
     JOIN products ON products.id = bundle_items.product_id
     WHERE bundle_items.bundle_id = ?"
);

if ($result->num_rows === 0) {
    echo "<p>Our next collection is coming soon.</p>";
}

while ($bundle = $result->fetch_assoc()) {

    $id = (int) $bundle["id"];

    $name = htmlspecialchars(
        $bundle["bundle_name"], ENT_QUOTES, "UTF-8"
    );

    $description = htmlspecialchars(
        $bundle["description"], ENT_QUOTES, "UTF-8"
    );

    $image = htmlspecialchars(
        $bundle["image_url"] ?? "", ENT_QUOTES, "UTF-8"
    );

    $tag = htmlspecialchars(
        $bundle["aesthetic_tag"], ENT_QUOTES, "UTF-8"
    );

    echo "
        <article class='lookbook-card'>

            <div class='lookbook-image'>
                <img src='$image' alt='$name'>
            </div>

            <div class='lookbook-information'>

                <p class='eyebrow'>$tag EDIT</p>

                <h2>$name</h2>

                <p class='lookbook-description'>$description</p>

                <details class='lookbook-pieces'>

                    <summary>Discover the pieces</summary>
    ";

    $stmt->bind_param("i", $id);
    $stmt->execute();

    $items = $stmt->get_result();

    while ($product = $items->fetch_assoc()) {

        $productId = (int) $product["id"];

        $productName = htmlspecialchars(
            $product["name"], ENT_QUOTES, "UTF-8"
        );

        $productImage = htmlspecialchars(
            $product["image_url"] ?? "", ENT_QUOTES, "UTF-8"
        );

        $productPrice = number_format($product["price"], 2);

        echo "
            <div class='lookbook-piece'>

                <img src='$productImage' alt='$productName'>

                <div>
                    <h4>$productName</h4>
                    <p>€$productPrice</p>


                    <button type='button'
                            class='add-to-cart'
                            data-id='$productId'>
                        View Product
                    </button>
                </div>

            </div>
        ";
    }

    echo "
                </details>
            </div>
        </article>
    ";
}

$stmt->close();
$conn->close();
?>
