
<?php
session_start();
require_once "db.php";

header("Content-Type: text/html; charset=UTF-8");
header("Cache-Control: no-store");

if (!isset($_SESSION["user_id"])) {
    http_response_code(401);
    echo "<p>Please sign in to view your saved pieces.</p>";
    exit;
}

$userId = (int) $_SESSION["user_id"];

$stmt = $conn->prepare(
    "SELECT products.*
     FROM wishlist
     JOIN products ON wishlist.product_id = products.id
     WHERE wishlist.user_id = ?
     ORDER BY wishlist.created_at DESC"
);

$stmt->bind_param("i", $userId);
$stmt->execute();

$result = $stmt->get_result();

echo "<h2>Saved Pieces</h2>";

if ($result->num_rows === 0) {
    echo "<p class='account-empty'>Your curated collection starts here.</p>";
    echo "<p>Tap the heart on any product to save it.</p>";
}

while ($product = $result->fetch_assoc()) {

    $id = (int) $product["id"];
    $name = htmlspecialchars($product["name"], ENT_QUOTES, "UTF-8");
    $image = htmlspecialchars($product["image_url"], ENT_QUOTES, "UTF-8");
    $price = number_format($product["price"], 2);

    echo "
        <article class='saved-item'>

            <img src='$image' alt='$name'>

            <div class='saved-item-details'>

                <h3>$name</h3>
                <p>€$price</p>

                <button type='button'
                        class='add-to-cart'
                        data-id='$id'>
                    Add to Basket
                </button>

                <button type='button'
                        class='wishlist-button saved'
                        data-id='$id'
                        aria-label='Remove $name from saved pieces'
                        aria-pressed='true'>
                    ♥
                </button>

            </div>

        </article>
    ";
}

$stmt->close();
$conn->close();
?>
