
<?php
session_start();

$cartCount = array_sum($_SESSION["cart"] ?? []);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KorporateChikka | Shop</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="icon" type="image/svg+xml" href="images/favicon.svg">
</head>
<body>

    <header>
        <a class="logo" href="index.php">KorporateChikka.</a>

        <nav>
            <a href="index.php">Shop</a>
            <span>Lookbooks</span>
            <span>Account</span>
  <button id="cart-count" class="bag-button">
    Bag (<?php echo $cartCount; ?>)
</button>
        </nav>
    </header>

    <main>
        <section class="intro">
            <p class="eyebrow">THE CORPORATE EDIT</p>
            <h1>Dress for where you're going.</h1>
            <p>Affordable workwear for your next chapter.</p>
        </section>

        <div class="shop-layout">

            <aside class="filters">
                <h3>Shop by occasion</h3>

                <button class="filter active" data-tag="All">
                    All Products
                </button>

                <button class="filter" data-tag="Interview">
                    Interview
                </button>

                <button class="filter" data-tag="Internship">
                    Internship
                </button>

                <button class="filter" data-tag="Corporate Sleek">
                    Corporate Sleek
                </button>
            </aside>

            <section class="shop">
                <p class="eyebrow">HOME / SHOP</p>
                <h2>Products</h2>

                <input type="search" id="search"
                       placeholder="Search our collection...">

                <p id="product-count"></p>

                <div id="product-grid">
                    Loading products...
                </div>
            </section>

        </div>
    </main>

    <footer>
        KorporateChikka. | Your career. Your wardrobe.
    </footer>

   <div id="cart-panel" hidden>
    <button type="button" id="close-cart">Close ×</button>
    <div id="cart-content"></div>
</div>

<script src="javascript/shop.js"></script>

</body>
</html>
