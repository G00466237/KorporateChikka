<?php
session_start();
require_once "cartHelper.php";

$cartCount = getCartCount();
$isLoggedIn = isset($_SESSION["user_id"]);
$username = htmlspecialchars($_SESSION["username"] ?? "", ENT_QUOTES, "UTF-8");
?>
<!DOCTYPE html>
<html lang="en">
    <link rel="stylesheet" href="css/lookbook-selector.css?v=<?php echo filemtime(__DIR__ . '/css/lookbook-selector.css'); ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KorporateChikka | Dress with purpose</title>
    <link rel="stylesheet" href="css/style.css?v=<?php echo filemtime(__DIR__ . '/css/style.css'); ?>">
    <link rel="icon" type="image/png" href="images/favicon.png?v=3">
</head>
<body>

    <div class="brand-note">Considered style. Confident beginnings.</div>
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
       
<section class="noir-campaign">
    <div class="noir-copy">
        <p class="eyebrow">THE WINTER EDIT / 01</p>
        <h1>The Noir Edit.</h1>
        <p>Confidence is always in season.</p>
        <button type="button" class="noir-link" data-shop-tag="All">
            Shop the collection
        </button>
    </div>

    <div class="noir-art">
        <img class="noir-mono" src="images/campaigns/noir-mono.png" alt="">
        <img class="noir-colour" src="images/campaigns/noir-colour.png" alt="The Noir fashion campaign">
    </div>
</section>

        

<section class="winter-journal">
    <div class="journal-copy">
        <p class="eyebrow">THE WINTER JOURNAL / 01</p>
        <h2>A season of <em>distinction.</em></h2>
        <p>Rich textures. Refined silhouettes. Quiet confidence.</p>
        <span class="journal-line"></span>
    </div>


    
 <div class="journal-hold">
    <div class="journal-image">
      <img src="images/campaigns/winter-detail.jpg" alt="Winter fashion textures" loading="lazy">
    </div>
</div>
       
  
</section>

            <section class="kc-feature">
                
<div class="winter-gallery">
    <img class="winter-photo" src="images/campaigns/winter-cream.png" alt="Cream winter styling">

    <img class="winter-photo" src="images/campaigns/winter-chocolate.png" alt="Chocolate winter styling" hidden>

    <img class="winter-photo" src="images/campaigns/winter-silver.png" alt="Silver winter styling" hidden>

    <img class="winter-photo" src="images/campaigns/winter-alpine.png" alt="Alpine winter styling" hidden>

    <button type="button" id="winter-prev" aria-label="Previous image">‹</button>

    <button type="button" id="winter-next" aria-label="Next image">›</button>

    <span id="winter-counter">01 / 04</span>
</div>

                <div class="feature-copy"><p class="eyebrow">The Lookbook / 01</p><h2>Inspiration,<br><em>made wearable.</em></h2><p>Thoughtfully curated pieces. Endless ways to make them yours.</p><button type="button" class="kc-cta" id="home-lookbooks">Explore Lookbooks <span>↗</span></button></div>
            </section>
            <section class="kc-editorial kc-philosophy"><p class="eyebrow">The KorporateChikka philosophy</p><h2>Ambition looks <em>good on you.</em></h2><p>Professional dressing should feel personal, considered and accessible.</p><button type="button" class="kc-link" id="home-curated">Find your next chapter ↗</button></section>
        </section>
      <section class="intro" hidden>
    <div class="collection-editorial">
        <img src="images/campaigns/collection-editorial.jpg"
             alt="Monochrome fashion editorial">
    </div>

    <p class="eyebrow">THE COLLECTION / 03</p>
    <h1>Dress for where <em>you're going.</em></h1>
    <p>Timeless pieces. Everyday ambition.</p>
    <span class="journal-line"></span>
</section>

        <div class="shop-layout" id="shop-section" hidden>

            <aside class="filters">
                

                <button class="filter active" data-tag="All">
                    All pieces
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
                

                <input type="search" id="search"
                       placeholder="Search our collection..." aria-label="Search our collection">

                <div class="catalogue-toolbar">
                <p id="product-count" role="status"></p>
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
</div>

                <div id="product-grid">
                    Loading products...
                </div>
            </section>

        </div>

        <section id="lookbooks-section" hidden>
    <div class="inspiration-intro">
        <p class="eyebrow">THE STYLE JOURNAL / 01</p>
        <h2>A wardrobe of <em>possibilities.</em></h2>
        <p>Discover what inspires you. Save what feels like you.</p>
        <span class="journal-line" aria-hidden="true"></span>
    </div>
    <section class="inspiration-board" aria-label="Inspiration board">
        <div class="inspiration-toolbar"><h3>The inspiration board</h3><button type="button" id="inspiration-saved-link">☆ Saved inspiration</button></div>
        <p id="inspiration-message" role="status"></p>
        <div id="inspiration-grid"></div>
    </section>

    <div class="lookbooks-intro">

        <p class="eyebrow">CURATED BY KORPORATECHIKKA</p>

        <h2>Dress for your <em>next chapter.</em></h2>

        <p>
            From inspiration to your own wardrobe.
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

    <footer class="kc-footer">
 <div class="kc-footer-top">
    <div class="kc-footer-nav">
        <p class="eyebrow">Discover</p>
        <button type="button" data-shop-tag="All">The collection</button>
        <button type="button" id="footer-lookbooks">Lookbooks</button>
        <button type="button" data-shop-tag="Interview">Interview edit</button>
    </div>

    <div class="kc-footer-nav">
        <p class="eyebrow">Client services</p>
        <button type="button" id="footer-account">My account</button>
        <button type="button" id="footer-orders">My orders</button>
        <button type="button" id="footer-bag">Shopping bag</button>
    </div>

    <div class="kc-footer-nav">
        <p class="eyebrow">Your experience</p>
        <button type="button" id="cookie-settings">Cookie preferences</button>
        <span>Designed for your next chapter.</span>
    </div>
</div>
<div class="kc-footer-bottom">
    <span>© 2026 KorporateChikka</span>

    <span class="kc-footer-signature">KorporateChikka</span>

    <span class="kc-footer-region">
        <span>Country / Region</span>
        Ireland (English)
    </span>
</div>
    </footer>

   <div id="cart-panel" hidden>
    <div class="bag-header"><div><p class="eyebrow">YOUR SELECTION</p><h2>Shopping bag</h2></div><button type="button" id="close-cart" aria-label="Close shopping bag">×</button></div>
    <div id="cart-content"></div>
</div>

<section id="checkout-view" hidden aria-label="Checkout">
    <div class="checkout-top"><button type="button" id="checkout-back">← Back to bag</button><span>KorporateChikka.</span></div>
    <div id="checkout-content"></div>
</section>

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

    <button type="button" id="close-account" aria-label="Close account">
        ×
    </button>

    <div id="login-section" <?php echo $isLoggedIn ? "hidden" : ""; ?>>

        <p class="eyebrow">PRIVATE CLIENT AREA</p><h2>Welcome back.</h2><p class="account-intro">A wardrobe that’s uniquely yours.</p>

        <form id="login-form">

            <label for="login-email">Email</label>
            <input type="email" id="login-email"
                   name="email" required>

            <label for="login-password">Password</label>
            <div class="account-password"><input type="password" id="login-password"
                   name="password" required><button type="button" class="account-password-toggle" aria-pressed="false">Show</button></div>

            <button type="submit">Sign In</button>

        </form>

        <p id="login-message"></p>

        <p class="account-switch">
            <strong>Your next chapter awaits.</strong><span>Save the pieces you love and curate your personal style.</span>
            <button type="button" id="show-register">
                Create an account
            </button>
        </p>

    </div>

    <div id="register-section" hidden>

        <p class="eyebrow">YOUR NEXT CHAPTER</p><h2>Make it yours.</h2><p class="account-intro">Create an account to curate your personal wardrobe.</p>

        <form id="register-form">

            <label for="register-username">Username</label>
            <input type="text" id="register-username"
                   name="username" maxlength="50" required>

            <label for="register-email">Email</label>
            <input type="email" id="register-email"
                   name="email" maxlength="191" required>

            <label for="register-password">Password</label>
            <div class="account-password"><input type="password" id="register-password"
                   name="password" minlength="8" required><button type="button" class="account-password-toggle" aria-pressed="false">Show</button></div>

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

    <h2 id="welcome-message">Hello, <?php echo $username; ?>.</h2>

    <p>Your wardrobe. Your journey.</p>
<div class="account-menu">

    <button type="button" id="profile-button"><svg class="account-menu-icon" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.3"><circle cx="12" cy="7" r="4"/><path d="M4 22v-3a8 8 0 0 1 16 0v3"/></svg>
        <strong>My Profile</strong>
        <span>Manage your personal information</span>
    </button>

    <button type="button" id="orders-button"><svg class="account-menu-icon" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.3"><path d="M4 7h16l1 15H3L4 7ZM8 7V5a4 4 0 0 1 8 0v2"/></svg>
        <strong>My Orders</strong>
        <span>View your previous purchases</span>
    </button>

    <button type="button" id="wishlist-menu-button"><svg class="account-menu-icon" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.3"><path d="M12 21 3 12C-3 5 7 0 12 7c5-7 15-2 9 5Z"/></svg>
        <strong>Saved Pieces</strong>
        <span>Your personally curated collection</span>
    </button>
    <button type="button" id="saved-inspiration-button"><svg class="account-menu-icon" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.3"><path d="M6 3h12v18l-6-4-6 4Z"/></svg><strong>Saved Inspiration</strong><span>Your personal style board</span></button>

</div>

<button type="button" id="account-back" hidden>← Back to my account</button><div id="profile-content" hidden>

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

        <div class="account-password"><input type="password"
               id="current-password"
               name="current_password"
               autocomplete="current-password"
               required><button type="button" class="account-password-toggle" aria-pressed="false">Show</button></div>

        <label for="new-password">New password (optional)</label>

        <div class="account-password"><input type="password"
               id="new-password"
               name="new_password"
               autocomplete="new-password"
               minlength="8"><button type="button" class="account-password-toggle" aria-pressed="false">Show</button></div>

        <button type="submit">Save Changes</button>

        <p id="profile-message" role="status"></p>

    </form>

</div>

    <div id="orders-content" hidden></div>
    <div id="wishlist-content" hidden></div>
    <div id="saved-inspiration-content" hidden></div>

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
<script src="javascript/inspiration.js?v=<?php echo filemtime(__DIR__ . '/javascript/inspiration.js'); ?>"></script>
<script src="javascript/lookbook-selector.js?v=<?php echo filemtime(__DIR__ . '/javascript/lookbook-selector.js'); ?>"></script>
</body>
</html>
