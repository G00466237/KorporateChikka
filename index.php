
<?php
session_start();
require_once "cartHelper.php";

$cartCount = getCartCount();
$isLoggedIn = isset($_SESSION["user_id"]);
$username = htmlspecialchars($_SESSION["username"] ?? "", ENT_QUOTES, "UTF-8");
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KorporateChikka | Dress with purpose</title>
    <link rel="stylesheet" href="css/style.css?v=<?php echo filemtime(__DIR__ . '/css/style.css'); ?>">
    <link rel="icon" type="image/svg+xml" href="images/favicon.svg">
</head>
<body>

    <header class="brand-header">
        <nav class="brand-nav" aria-label="Main navigation">
            <button type="button" id="home-button">Home</button>
            <a href="index.php">Shop</a>
            <button type="button" id="lookbooks-button">Lookbooks</button>
        </nav>
        <a class="logo" href="index.php">KorporateChikka.</a>
        <div class="brand-actions">
            <button type="button" id="brand-search" aria-label="Search">Search</button>
            <button type="button" id="account-button"><?php echo $isLoggedIn ? $username : "Account"; ?></button>
            <button type="button" id="cart-count" class="bag-button">Bag (<?php echo $cartCount; ?>)</button>
        </div>
    </header>

    <main>
        <section id="home-section">
            <div class="campaign-hero">
                <div class="campaign-copy">
                    <p class="eyebrow">THE CORPORATE EDIT / 01</p>
                    <h1>Dress for where<br>you're going.</h1>
                    <p>Considered wardrobes. Confident beginnings.</p>
                    <button class="editorial-button" data-shop-tag="All">Discover the collection</button>
                </div>
            </div>
            <section class="editorial-section">
                <p class="eyebrow">A WARDROBE FOR EVERY CHAPTER</p>
                <h2>Find your next look.</h2>
                <div class="occasion-grid">
                    <button class="occasion-card" data-shop-tag="Interview"><span class="occasion-image occasion-one"></span><span class="occasion-title">First Impressions</span><span>Interview edit →</span></button>
                    <button class="occasion-card" data-shop-tag="Internship"><span class="occasion-image occasion-two"></span><span class="occasion-title">The Next Chapter</span><span>Internship edit →</span></button>
                    <button class="occasion-card" data-shop-tag="Corporate Sleek"><span class="occasion-image occasion-three"></span><span class="occasion-title">Quiet Authority</span><span>Corporate edit →</span></button>
                </div>
            </section>
            <section class="editorial-feature">
                <div class="feature-image"></div>
                <div class="feature-copy"><p class="eyebrow">THE LOOKBOOK EDIT</p><h2>Inspiration, made wearable.</h2><p>Discover curated looks and shop the pieces that make them yours.</p><button class="editorial-button" id="home-lookbooks">Explore Lookbooks</button></div>
            </section>
            <section class="editorial-section"><p class="eyebrow">OUR PHILOSOPHY</p><h2>Style with purpose.</h2><p>Professional dressing should feel personal, considered and accessible.</p></section>
        </section>
        <section class="intro" hidden>
            <p class="eyebrow">THE CORPORATE EDIT</p>
            <h1>Dress for where you're going.</h1>
            <p>Affordable workwear for your next chapter.</p>
        </section>

        <div class="shop-layout" id="shop-section" hidden>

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
                <div class="sort-control">
    <label for="sort-products">Sort by:</label>

    <select id="sort-products">
        <option value="featured">Featured</option>
        <option value="price_asc">Price: Low to High</option>
        <option value="price_desc">Price: High to Low</option>
        <option value="newest">Newest Arrivals</option>
        <option value="name_asc">Name: A–Z</option>
    </select>
</div>

                <div id="product-grid">
                    Loading products...
                </div>
            </section>

        </div>

        <section id="lookbooks-section" hidden>

    <div class="lookbooks-intro">

        <p class="eyebrow">THE KORPORATECHIKKA EDIT</p>

        <h2>Considered pieces. Complete looks.</h2>

        <p>
            Curated outfits for every chapter of your career.
        </p>

    </div>

    <div id="lookbooks-grid"></div>

</section>

<section id="recently-viewed-section" hidden>

    <p class="eyebrow">WORTH ANOTHER LOOK</p>

    <h2>Recently Viewed</h2>

    <div id="recently-viewed-grid"></div>

</section>

    </main>

    <footer>
        <div class="footer-brand">KorporateChikka.</div>
        <p>Your career. Your wardrobe.</p>
        <div class="footer-links"><button type="button" data-shop-tag="All">Shop the collection</button><button type="button" id="footer-lookbooks">Lookbooks</button></div>
        <button type="button" id="cookie-settings">
    Cookie Preferences
</button>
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

    <section id="recommendations-section" hidden>

        <p class="eyebrow">CURATED FOR YOU</p>

        <h3>Complete Your Wardrobe</h3>

        <div id="recommendations-grid"></div>

    </section>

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

    <p class="eyebrow">YOUR PERSONAL SPACE</p>

    <h2 id="welcome-message">Welcome, <?php echo $username; ?></h2>

    <p>Your wardrobe. Your journey.</p>
<div class="account-menu">

    <button type="button" id="profile-button">
        <strong>My Profile</strong>
        <span>Manage your personal information</span>
    </button>

    <button type="button" id="orders-button">
        <strong>My Orders</strong>
        <span>View your previous purchases</span>
    </button>

    <button type="button" id="wishlist-menu-button">
        <strong>Saved Pieces</strong>
        <span>Your personally curated collection</span>
    </button>

</div>

<div id="profile-content" hidden>

    <p class="eyebrow">YOUR DETAILS</p>

    <h3>Personal Information</h3>

    <p id="membership-date"></p>

    <form id="profile-form">

        <label for="profile-username">Username</label>

        <input type="text"
               id="profile-username"
               name="username"
               maxlength="50"
               required>

        <label for="profile-email">Email address</label>

        <input type="email"
               id="profile-email"
               name="email"
               maxlength="191"
               required>

        <h3>Account Security</h3>

        <label for="current-password">Current password</label>

        <input type="password"
               id="current-password"
               name="current_password"
               autocomplete="current-password"
               required>

        <label for="new-password">New password (optional)</label>

        <input type="password"
               id="new-password"
               name="new_password"
               autocomplete="new-password"
               minlength="8">

        <button type="submit">Save Changes</button>

        <p id="profile-message" role="status"></p>

    </form>

</div>

    <div id="orders-content" hidden></div>
    <div id="wishlist-content" hidden></div>

    <button type="button" id="logout-button">
        Sign Out
    </button>

</div>

</div>

<div id="cookie-banner"
     <?php echo isset($_COOKIE["kc_preferences"]) ? "hidden" : ""; ?>>

    <p class="eyebrow">YOUR PRIVACY MATTERS</p>

    <h2>A more personal experience.</h2>

    <p>
        We use essential cookies to keep your shopping experience
        running smoothly. With your permission, we also remember
        recently viewed pieces to personalise your experience.
    </p>

    <div class="cookie-actions">

        <button type="button" id="accept-cookies">
            Accept All
        </button>

        <button type="button" id="reject-cookies">
            Reject Optional
        </button>

        <button type="button" id="customise-cookies">
            Customise
        </button>

    </div>

    <div id="cookie-options" hidden>

        <div class="cookie-option">
            <div>
                <strong>Essential cookies</strong>
                <p>Required for your account and shopping bag.</p>
            </div>
            <span>Always active</span>
        </div>

        <div class="cookie-option">
            <div>
                <strong>Personalisation</strong>
                <p>Remember your recently viewed pieces.</p>
            </div>

            <input type="checkbox"
                   id="personalisation-cookies"
                   aria-label="Allow personalisation"
                   <?php echo ($_COOKIE["kc_preferences"] ?? "") === "all" ? "checked" : ""; ?>>
        </div>

        <button type="button" id="save-cookie-preferences">
            Save Preferences
        </button>

    </div>

    <p id="cookie-message" role="status"></p>

</div>
<script src="javascript/variants.js?v=<?php echo filemtime(__DIR__ . '/javascript/variants.js'); ?>"></script>
<script src="javascript/shop.js?v=<?php echo filemtime(__DIR__ . '/javascript/shop.js'); ?>"></script>
</body>
</html>
