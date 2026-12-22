
<?php
session_start();

$cartCount = array_sum($_SESSION["cart"] ?? []);
$isLoggedIn = isset($_SESSION["user_id"]);
$username = htmlspecialchars($_SESSION["username"] ?? "", ENT_QUOTES, "UTF-8");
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
   <button type="button" id="account-button">
    <?php echo $isLoggedIn ? $username : "Account"; ?>
</button>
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

<div id="product-panel" hidden>

    <button type="button" id="close-product">
        Close ×
    </button>

    <div id="product-details"></div>

</div>

<div id="account-panel" hidden>

    <button type="button" id="close-account">
        Close ×
    </button>

    <div id="login-section" <?php echo $isLoggedIn ? "hidden" : ""; ?>>

        <h2>Welcome Back</h2>

        <form id="login-form">

            <label for="login-email">Email</label>
            <input type="email" id="login-email"
                   name="email" required>

            <label for="login-password">Password</label>
            <input type="password" id="login-password"
                   name="password" required>

            <button type="submit">Sign In</button>

        </form>

        <p id="login-message"></p>

        <p class="account-switch">
            New to KorporateChikka?
            <button type="button" id="show-register">
                Create an account
            </button>
        </p>

    </div>

    <div id="register-section" hidden>

        <h2>Create an Account</h2>

        <form id="register-form">

            <label for="register-username">Username</label>
            <input type="text" id="register-username"
                   name="username" maxlength="50" required>

            <label for="register-email">Email</label>
            <input type="email" id="register-email"
                   name="email" maxlength="191" required>

            <label for="register-password">Password</label>
            <input type="password" id="register-password"
                   name="password" minlength="8" required>

            <button type="submit">Create Account</button>

        </form>

        <p id="register-message"></p>

        <p class="account-switch">
            Already have an account?
            <button type="button" id="show-login">
                Sign In
            </button>
        </p>

    </div>

    <div id="logged-in-section" <?php echo $isLoggedIn ? "" : "hidden"; ?>>

    <h2 id="welcome-message">Welcome, <?php echo $username; ?></h2>

        <p>Welcome to your KorporateChikka account.</p>

        <button type="button" id="logout-button">
            Sign Out
        </button>

    </div>

</div>

<script src="javascript/shop.js"></script>

</body>
</html>
