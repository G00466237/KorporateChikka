console.log("Shop JS loaded");

let selectedTag = "All";
let selectedSort = "featured";

async function loadProducts() {

    const search = document.getElementById("search").value;

    const url = "getProducts.php?tag="
        + encodeURIComponent(selectedTag)
        + "&search="
        + encodeURIComponent(search)
        + "&sort="
        + encodeURIComponent(selectedSort);
    try {

        const response = await fetch(url);

        if (!response.ok) {
            throw new Error("Request failed");
        }

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("product-grid").innerHTML
                = data.html;

            document.getElementById("product-count").textContent
                = data.count + " products found";
        }

    } catch (error) {

        document.getElementById("product-grid").textContent
            = "Unable to load products.";

        console.error(error);
    }
}

document.querySelectorAll(".filter").forEach(button => {

    button.addEventListener("click", function () {

        document.querySelectorAll(".filter").forEach(btn => {
            btn.classList.remove("active");
        });

        this.classList.add("active");

        selectedTag = this.dataset.tag;

        loadProducts();
    });
});

document.getElementById("search")
    .addEventListener("input", loadProducts);

loadProducts();

document.addEventListener("click", async function (event) {

    const button = event.target.closest(".add-to-cart");

    if (!button) return;

    if (!button.closest("#product-details")) {
        await openProduct(button.dataset.id);
        return;
    }

    const controls = document.querySelector("#product-details .product-variants");
    if (!controls?.dataset.variantId) {
        alert("Please select a size first.");
        return;
    }

    const formData = new FormData();
    formData.append("variant_id", controls.dataset.variantId);
    formData.append("quantity", controls.dataset.quantity);
    button.disabled = true;
    try {
        const response = await fetch("addToCart.php", {
            method: "POST",
            body: formData
        });
        const data = await response.json();
        if (data.status === "success") {
            document.getElementById("cart-count").textContent = "Bag (" + data.count + ")";
            button.textContent = "Added to Basket";
            setTimeout(function () {
    button.textContent = "Add to Basket";
    button.disabled = false;
}, 1500);
        } else {
            alert(data.message || "Unable to add product.");
        }
    } catch (error) {
        alert("Something went wrong.");
    } finally {
        button.disabled = false;
    }
});

document.getElementById("cart-count")
    .addEventListener("click", async function () {

    try {
        const response = await fetch("getCart.php");

        if (!response.ok) {
            throw new Error("Unable to load bag");
        }

        const html = await response.text();

        document.getElementById("cart-content")
            .innerHTML = html;

        document.getElementById("cart-panel")
            .hidden = false;

    } catch (error) {
        alert("Unable to load shopping bag.");
    }
});

document.getElementById("close-cart")
    .addEventListener("click", function () {
        document.getElementById("cart-panel").hidden = true;
    });

    document.getElementById("cart-content")
    .addEventListener("click", async function (event) {

    const button = event.target.closest(".remove-item");

    if (!button) return;

    const formData = new FormData();
    formData.append("id", button.dataset.id);

    try {
        const response = await fetch("removeFromCart.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("cart-count")
                .textContent = "Bag (" + data.count + ")";

            document.getElementById("cart-count").click();
        }

    } catch (error) {
        alert("Unable to remove product.");
    }
});


async function openProduct(id) {

    try {

        const response = await fetch(
            "getProduct.php?id=" + encodeURIComponent(id)
        );

        const data = await response.json();

        if (data.status !== "success") return;

        const item = data.product;

        const details = document.getElementById("product-details");

        details.replaceChildren();

        const image = document.createElement("img");
        image.src = item.image_url;
        image.alt = item.name;

        const name = document.createElement("h2");
        name.textContent = item.name;

        const description = document.createElement("p");
        description.textContent = item.description;

        const price = document.createElement("p");
        price.textContent = "€" + Number(item.price).toFixed(2);

        const button = document.createElement("button");

        button.className = "add-to-cart";
        button.dataset.id = item.id;
        button.textContent = "Add to Basket";

        const gallery = document.createElement("div");
        gallery.className = "kc-product-gallery";
        const thumbnails = document.createElement("div");
        thumbnails.className = "kc-gallery-thumbnails";
        gallery.append(image, thumbnails);

        function updateGallery(mainImage) {
            const sources = mainImage === item.image_url
                ? [...new Set([mainImage, ...(data.images || [])])]
                : [mainImage];
            image.src = mainImage;
            thumbnails.replaceChildren();
            sources.filter(Boolean).forEach(function (src, index) {
                const thumb = document.createElement("button");
                thumb.type = "button";
                thumb.setAttribute("aria-label", "View photograph " + (index + 1));
                thumb.setAttribute("aria-pressed", String(index === 0));
                const photo = document.createElement("img");
                photo.src = src;
                photo.alt = "";
                thumb.appendChild(photo);
                thumb.addEventListener("click", function () {
                    image.src = src;
                    thumbnails.querySelectorAll("button").forEach(b => b.setAttribute("aria-pressed", String(b === thumb)));
                });
                thumbnails.appendChild(thumb);
            });
            thumbnails.hidden = sources.length < 2;
        }
        updateGallery(item.image_url);
        const variantControls = renderProductVariants(data.variants || [], image, item, data.colour_family || [], updateGallery);

        const information = document.createElement("div");
        information.className = "kc-product-information";
        const eyebrow = document.createElement("p");
        eyebrow.className = "eyebrow";
        eyebrow.textContent = "THE COLLECTION / " + item.category;
        price.className = "kc-detail-price";
        const disclosure = document.createElement("details");
        disclosure.className = "kc-product-disclosure";
        const summary = document.createElement("summary");
        summary.textContent = "Product details";
        disclosure.append(summary, description);
        information.append(eyebrow, name, price, variantControls, button, disclosure);
        details.append(gallery, information);

        renderMiniProducts(
            data.recommendations || [],
            "recommendations-grid"
        );

        document.getElementById("recommendations-section").hidden
            = !data.recommendations?.length;

        document.getElementById("product-panel").hidden = false;
        document.getElementById("product-panel").scrollTop = 0;

        loadRecentlyViewed();

    } catch (error) {

        console.error(error);

    }
}

document.addEventListener("click", function (event) {

    const product = event.target.closest(".view-product");

    if (!product) return;

    openProduct(product.dataset.id);

});


document.getElementById("close-product")
    .addEventListener("click", function () {

    document.getElementById("product-panel").hidden = true;

});


// Open account panel
document.getElementById("account-button")
    .addEventListener("click", function () {

    document.getElementById("account-panel").hidden = false;

});

// Close account panel
document.getElementById("close-account")
    .addEventListener("click", function () {

    document.getElementById("account-panel").hidden = true;

});

// Register a new user
document.getElementById("register-form")
    .addEventListener("submit", async function (event) {

    event.preventDefault();

    const formData = new FormData(this);

    const message = document.getElementById("register-message");

    try {

        const response = await fetch("register.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        message.textContent = data.message;

        if (data.status === "success") {

            message.style.color = "green";

            this.reset();

        } else {

            message.style.color = "red";

        }

    } catch (error) {

        message.textContent = "Something went wrong.";
        message.style.color = "red";

        console.error(error);
    }

});

// Switch between login and registration

function showAccountSection(section) {

    document.getElementById("login-section").hidden
        = section !== "login";

    document.getElementById("register-section").hidden
        = section !== "register";

    document.getElementById("logged-in-section").hidden
        = section !== "logged-in";
}

document.getElementById("show-register")
    .addEventListener("click", function () {

    showAccountSection("register");
});

document.getElementById("show-login")
    .addEventListener("click", function () {

    showAccountSection("login");
});

// Login

document.getElementById("login-form")
    .addEventListener("submit", async function (event) {

    event.preventDefault();

    const formData = new FormData(this);

    const message = document.getElementById("login-message");

    try {

        const response = await fetch("login.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("welcome-message")
                .textContent = "Hello, " + data.username + ".";

            document.getElementById("account-button")
                .textContent = data.username;

            showAccountSection("logged-in");
loadProducts();
            message.textContent = "";

            this.reset();

        } else {

            message.textContent = data.message;
            message.style.color = "red";

        }

    } catch (error) {

        message.textContent = "Unable to log in.";

        console.error(error);
    }

});

// Logout

document.getElementById("logout-button")
    .addEventListener("click", async function () {

    try {

        const response = await fetch("logout.php", {
            method: "POST"
        });

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("account-button")
                .textContent = "Account";

            showAccountSection("login");
            wishlistContent.hidden = true;
wishlistContent.innerHTML = "";
loadProducts();
        }

    } catch (error) {

        console.error(error);
    }

});


const checkoutView = document.getElementById("checkout-view");
const checkoutContent = document.getElementById("checkout-content");
document.getElementById("cart-content").addEventListener("click", async function(event) {
    const button = event.target.closest("#checkout-button");
    if (!button || button.disabled) return;
    button.disabled = true;
    try {
        const response = await fetch("getCheckout.php", {cache: "no-store"});
        if (!response.ok) throw new Error(await response.text());
        checkoutContent.innerHTML = await response.text();
        document.getElementById("close-cart").click();
        document.getElementById("product-panel").hidden = true;
        checkoutView.hidden = false;
        checkoutView.scrollTop = 0;
        document.getElementById("checkout-back").textContent = "← Back to bag";
        checkoutContent.querySelector("input[name=email]").focus();
    } catch (error) { alert(error.message || "Unable to open checkout."); }
    finally { button.disabled = false; }
});
document.getElementById("checkout-back").addEventListener("click", function() {
    if (checkoutContent.querySelector("button[type=submit]:disabled")) return;
    const confirmed = !!checkoutContent.querySelector(".checkout-confirmed");
    checkoutView.hidden = true;
    if (!confirmed) document.getElementById("cart-count").click();
});
checkoutContent.addEventListener("click", function(event) {
    if (event.target.closest(".checkout-finish")) checkoutView.hidden = true;
});
checkoutContent.addEventListener("submit", async function(event) {

    const form = event.target.closest("#checkout-form");
    if (!form) return;
    event.preventDefault();
    const button = form.querySelector("button[type=submit]");
    if (button.disabled) return;

    const message = document.getElementById("checkout-message");

    button.disabled = true;

    try {

        const response = await fetch("checkout.php", {
            method: "POST",
            body: new FormData(form)
        });

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("cart-count")
                .textContent = "Bag (0)";

            document.getElementById("checkout-back").textContent = "← Return to collection";
            checkoutContent.innerHTML = `
                <div class="checkout-confirmed">
                    <span class="checkout-check">✓</span>
                    <p class="eyebrow">YOUR NEXT CHAPTER</p>
                    <h1>Thank you for your order.</h1>
                    <p>Your order has been placed successfully.</p>
                    <p>Order reference: #${Number(data.order_id)}</p>
                    <p>Total: €${Number(data.total).toFixed(2)}</p>
                    <button type="button" class="checkout-finish">Continue shopping</button>
                </div>`;
            checkoutView.scrollTop = 0;

        } else {

            message.textContent = data.message;
            message.style.color = "red";

        }

    } catch (error) {

        message.textContent = "Unable to complete checkout.";
        message.style.color = "red";

        console.error(error);

    } finally {

        button.disabled = false;

    }

});


const ordersButton = document.getElementById("orders-button");
const ordersContent = document.getElementById("orders-content");

ordersButton.addEventListener("click", async function () {

    if (!ordersContent.hidden) {
        ordersContent.hidden = true;
        return;
    }

    ordersContent.hidden = false;
    wishlistContent.hidden = true;
    ordersContent.textContent = "Loading your orders...";

    try {

        const response = await fetch("getOrders.php", {
            cache: "no-store"
        });

        if (!response.ok) {
            throw new Error("Unable to retrieve orders.");
        }

        ordersContent.innerHTML = await response.text();

    } catch (error) {

        ordersContent.textContent = "Unable to load your orders.";
        console.error(error);

    }

});

document.getElementById("logout-button")
    .addEventListener("click", function () {

    ordersContent.hidden = true;
    ordersContent.innerHTML = "";

});

const wishlistContent = document.getElementById("wishlist-content");

async function loadWishlist() {

    wishlistContent.textContent = "Loading your saved pieces...";

    try {

        const response = await fetch("getWishlist.php", {
            cache: "no-store"
        });

        if (!response.ok) {
            throw new Error("Unable to load saved pieces.");
        }

        wishlistContent.innerHTML = await response.text();

    } catch (error) {

        wishlistContent.textContent = "Unable to load saved pieces.";
        console.error(error);

    }
}

document.getElementById("wishlist-menu-button")
    .addEventListener("click", async function () {

    if (!wishlistContent.hidden) {
        wishlistContent.hidden = true;
        return;
    }

    ordersContent.hidden = true;
    wishlistContent.hidden = false;

    await loadWishlist();

});

document.addEventListener("click", async function (event) {

    const button = event.target.closest(".wishlist-button");

    if (!button) return;

    const id = button.dataset.id;

    const formData = new FormData();
    formData.append("id", id);

    button.disabled = true;

    try {

        const response = await fetch("toggleWishlist.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "login_required") {

            showAccountSection("login");

            document.getElementById("account-panel").hidden = false;

            document.getElementById("login-message").textContent
                = data.message;

        } else if (data.status === "success") {

            document.querySelectorAll(".catalogue-swatch").forEach(swatch => {
                if (swatch.dataset.id === id) swatch.dataset.saved = String(data.saved);
            });

            document.querySelectorAll(".wishlist-button").forEach(heart => {

                if (heart.dataset.id === id) {

                    heart.classList.toggle("saved", data.saved);
                    heart.textContent = data.saved ? "♥" : "♡";
                    heart.setAttribute("aria-pressed", String(data.saved));

                }

            });

            if (!wishlistContent.hidden) {
                await loadWishlist();
            }

        } else {

            alert(data.message);

        }

    } catch (error) {

        console.error(error);
        alert("Unable to update saved pieces.");

    } finally {

        button.disabled = false;

    }

});

const lookbooksSection = document.getElementById("lookbooks-section");
const lookbooksGrid = document.getElementById("lookbooks-grid");
const shopSection = document.getElementById("shop-section");

document.getElementById("lookbooks-button")
    .addEventListener("click", async function () {

    document.getElementById("home-section").hidden = true;
    shopSection.hidden = true;
    lookbooksSection.hidden = false;
    window.scrollTo(0, 0);

    document.querySelector(".intro").hidden = true;

    lookbooksGrid.textContent = "Discovering your next look...";

    try {

        const response = await fetch("getLookbooks.php");

        if (!response.ok) {
            throw new Error("Unable to load lookbooks.");
        }

        lookbooksGrid.innerHTML = await response.text();

    } catch (error) {

        lookbooksGrid.textContent = "Unable to load the collection.";
        console.error(error);

    }

});

document.querySelector("nav a[href='index.php']")
    .addEventListener("click", function (event) {

    event.preventDefault();

    document.getElementById("home-section").hidden = true;
    lookbooksSection.hidden = true;
    shopSection.hidden = false;
    window.scrollTo(0, 0);

    document.querySelector(".intro").hidden = false;

    loadProducts();

});

document.addEventListener("click", async function (event) {

    const button = event.target.closest(".add-bundle");

    if (!button) return;

    const formData = new FormData();
    formData.append("id", button.dataset.id);

    const card = button.closest(".lookbook-card");
    const selects = [...card.querySelectorAll(".bundle-variant")];
    if (!selects.length || selects.some(select => !select.value)) {
        card.querySelector(".bundle-customisation").open = true;
        alert("Please select a colour and size for every piece.");
        return;
    }
    formData.append("variants", JSON.stringify(Object.fromEntries(selects.map(select => [select.dataset.product, select.value]))));

    button.disabled = true;

    try {

        const response = await fetch("addBundleToCart.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("cart-count").textContent
                = "Bag (" + data.count + ")";

            button.textContent = "Look Added to Bag ✓";

            setTimeout(function () {
                button.textContent = "Add Complete Look to Bag";
            }, 2000);

        } else {

            alert(data.message || "Unable to add this outfit.");

        }

    } catch (error) {

        console.error(error);
        alert("Unable to add this outfit.");

    } finally {

        button.disabled = false;

    }

});

document.getElementById("cart-content")
    .addEventListener("click", async function (event) {

    const button = event.target.closest(".remove-bundle");

    if (!button) return;

    const formData = new FormData();
    formData.append("id", button.dataset.id);

    button.disabled = true;

    try {

        const response = await fetch("removeBundleFromCart.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("cart-count").textContent
                = "Bag (" + data.count + ")";

            document.getElementById("cart-count").click();

        } else {

            alert("Unable to remove this outfit.");

        }

    } catch (error) {

        console.error(error);
        alert("Unable to remove this outfit.");

    } finally {

        button.disabled = false;

    }

});

document.getElementById("sort-products")
    .addEventListener("change", function () {

        selectedSort = this.value;
        loadProducts();

    });


function renderMiniProducts(products, containerId) {

    const container = document.getElementById(containerId);

    container.replaceChildren();

    products.forEach(function (product) {

        const card = document.createElement("button");

        card.type = "button";
        card.className = "mini-product view-product";
        card.dataset.id = product.id;

        const image = document.createElement("img");
        image.src = product.image_url;
        image.alt = product.name;

        const name = document.createElement("span");
        name.className = "mini-product-name";
        name.textContent = product.name;

        const price = document.createElement("span");
        price.className = "mini-product-price";
        price.textContent = "€" + Number(product.price).toFixed(2);

        card.append(image, name, price);

        container.appendChild(card);

    });

}

async function loadRecentlyViewed() {

    try {

        const response = await fetch("getRecentlyViewed.php", {
            cache: "no-store"
        });

        const data = await response.json();

        if (data.status === "success") {

            renderMiniProducts(
                data.products,
                "recently-viewed-grid"
            );

            document.getElementById("recently-viewed-section").hidden
                = data.products.length === 0;

        }

    } catch (error) {

        console.error(error);

    }

}

loadRecentlyViewed();


const profileContent = document.getElementById("profile-content");

document.getElementById("profile-button")
    .addEventListener("click", async function () {

    if (!profileContent.hidden) {
        profileContent.hidden = true;
        return;
    }

    ordersContent.hidden = true;
    wishlistContent.hidden = true;

    document.getElementById("profile-form").reset();
    document.getElementById("profile-message").textContent = "";

    try {

        const response = await fetch("getProfile.php");
        const data = await response.json();

        if (data.status === "success") {

            document.getElementById("profile-username")
                .value = data.profile.username;

            document.getElementById("profile-email")
                .value = data.profile.email;

            const date = new Date(
                data.profile.created_at.substring(0, 10) + "T00:00:00"
            );

            document.getElementById("membership-date")
                .textContent = "Member since " +
                date.toLocaleDateString("en-IE", {
                    month: "long",
                    year: "numeric"
                });

            profileContent.hidden = false;

        } else {

            alert("Unable to load your profile.");

        }

    } catch (error) {

        console.error(error);
        alert("Unable to load your profile.");

    }

});

document.getElementById("profile-form")
    .addEventListener("submit", async function (event) {

    event.preventDefault();

    const message = document.getElementById("profile-message");
    const button = this.querySelector("button[type='submit']");

    button.disabled = true;

    try {

        const response = await fetch("updateProfile.php", {
            method: "POST",
            body: new FormData(this)
        });

        const data = await response.json();

        message.textContent = data.message;
        message.style.color =
            data.status === "success" ? "green" : "red";

        if (data.status === "success") {

            document.getElementById("account-button")
                .textContent = data.username;

            document.getElementById("welcome-message")
                .textContent = "Hello, " + data.username + ".";

        }

    } catch (error) {

        message.textContent = "Unable to save changes.";
        message.style.color = "red";

    } finally {

        document.getElementById("current-password").value = "";
        document.getElementById("new-password").value = "";

        button.disabled = false;

    }

});

["orders-button", "wishlist-menu-button", "logout-button"]
    .forEach(function (id) {

        document.getElementById(id)
            .addEventListener("click", function () {

            profileContent.hidden = true;

            document.getElementById("profile-form").reset();

            document.getElementById("profile-message")
                .textContent = "";

        });

    });

const cookieBanner = document.getElementById("cookie-banner");
const cookieOptions = document.getElementById("cookie-options");
const personalisationCookies = document.getElementById("personalisation-cookies");

async function saveCookiePreferences(personalisation) {

    const formData = new FormData();

    formData.append(
        "personalisation",
        personalisation ? "1" : "0"
    );

    try {

        const response = await fetch("saveCookiePreferences.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "success") {

            personalisationCookies.checked = personalisation;

            cookieBanner.hidden = true;
            cookieOptions.hidden = true;

            loadRecentlyViewed();

        } else {

            document.getElementById("cookie-message")
                .textContent = "Unable to save preferences.";

        }

    } catch (error) {

        console.error(error);

        document.getElementById("cookie-message")
            .textContent = "Unable to save preferences.";

    }

}

document.getElementById("accept-cookies")
    .addEventListener("click", function () {

        saveCookiePreferences(true);

    });

document.getElementById("reject-cookies")
    .addEventListener("click", function () {

        saveCookiePreferences(false);

    });

document.getElementById("customise-cookies")
    .addEventListener("click", function () {

        cookieOptions.hidden = !cookieOptions.hidden;

    });

document.getElementById("save-cookie-preferences")
    .addEventListener("click", function () {

        saveCookiePreferences(personalisationCookies.checked);

    });

document.getElementById("cookie-settings")
    .addEventListener("click", function () {

        cookieBanner.hidden = false;
        cookieOptions.hidden = false;

        document.getElementById("cookie-message")
            .textContent = "";

    });

const homeSection = document.getElementById("home-section");
const shopLink = document.querySelector("nav a[href='index.php']");
document.getElementById("home-button").addEventListener("click", function () {
    homeSection.hidden = false;
    shopSection.hidden = true;
    lookbooksSection.hidden = true;
    document.querySelector(".intro").hidden = true;
    window.scrollTo(0, 0);
});
document.querySelectorAll("[data-shop-tag]").forEach(button => {
    button.addEventListener("click", function () {
        shopLink.click();
        document.querySelectorAll(".filter").forEach(filter => {
            if (filter.dataset.tag === button.dataset.shopTag) filter.click();
        });
    });
});
["home-lookbooks", "footer-lookbooks"].forEach(id => {
    document.getElementById(id).addEventListener("click", () => document.getElementById("lookbooks-button").click());
});
document.getElementById("brand-search").addEventListener("click", function () {
    shopLink.click();
    document.getElementById("search").focus();
});

const winterPhotos = document.querySelectorAll(".winter-photo");
let winterPhotoIndex = 0;

function changeWinterPhoto(direction) {
    winterPhotoIndex =
        (winterPhotoIndex + direction + winterPhotos.length)
        % winterPhotos.length;

    winterPhotos.forEach((photo, index) => {
        photo.hidden = index !== winterPhotoIndex;
    });

    document.getElementById("winter-counter").textContent =
        String(winterPhotoIndex + 1).padStart(2, "0") +
        " / " +
        String(winterPhotos.length).padStart(2, "0");
}

if (winterPhotos.length) {
    document.getElementById("winter-prev").addEventListener("click", () => {
        changeWinterPhoto(-1);
    });

    document.getElementById("winter-next").addEventListener("click", () => {
        changeWinterPhoto(1);
    });
}

const winterJournal = document.querySelector(".winter-journal");

if (winterJournal && "IntersectionObserver" in window) {
    winterJournal.classList.add("journal-animate");

    const journalObserver = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add("is-visible");
                journalObserver.unobserve(entry.target);
            }
        });
    }, {
        threshold: 0.5
    });

    winterJournal.querySelectorAll(".journal-copy, .journal-image")
        .forEach(element => journalObserver.observe(element));
}

document.querySelector(".journal-image")?.addEventListener("pointermove", function (event) {
    if (event.pointerType === "mouse" && this.classList.contains("is-visible")) {
        this.classList.add("is-explored");
    }
});

document.getElementById("footer-account").addEventListener("click", () => {
    document.getElementById("account-button").click();
});

document.getElementById("footer-orders").addEventListener("click", () => {
    document.getElementById("account-button").click();

    if (document.getElementById("logged-in-section").hidden) {
        showAccountSection("login");
    } else if (document.getElementById("orders-content").hidden) {
        document.getElementById("orders-button").click();
    }
});

document.getElementById("footer-bag").addEventListener("click", () => {
    document.getElementById("cart-count").click();
});

document.getElementById("home-curated").addEventListener("click", function () {
    document.getElementById("lookbooks-button").click();

    document.querySelector("#lookbooks-section .lookbooks-intro")
        .scrollIntoView({
            behavior: "smooth",
            block: "start"
        });
});

document.getElementById("product-grid").addEventListener("click", function (event) {
    const swatch = event.target.closest(".catalogue-swatch");
    if (!swatch) return;
    const card = swatch.closest(".product-card");
    const heart = card.querySelector(".wishlist-button");
    if (heart.disabled) return;
    card.querySelectorAll(".catalogue-swatch").forEach(option => {
        option.setAttribute("aria-pressed", String(option === swatch));
    });
    card.querySelectorAll(".view-product, .add-to-cart, .wishlist-button").forEach(element => {
        element.dataset.id = swatch.dataset.id;
    });
    const image = card.querySelector(".product-image img");
    image.src = swatch.dataset.image;
    image.alt = swatch.dataset.name;
    card.querySelector("h3").textContent = swatch.dataset.name;
    card.querySelector(".price").textContent = "€" + swatch.dataset.price;
    const saved = swatch.dataset.saved === "true";
    heart.classList.toggle("saved", saved);
    heart.textContent = saved ? "♥" : "♡";
    heart.setAttribute("aria-pressed", String(saved));
    heart.setAttribute("aria-label", "Save or unsave " + swatch.dataset.name);
});

 document.addEventListener("keydown", function (event) {
    if (event.key === "Escape" && !document.getElementById("product-panel").hidden && document.getElementById("account-panel").hidden && document.getElementById("cart-panel").hidden) {
        document.getElementById("close-product").click();
    }
});

const bagPanel = document.getElementById("cart-panel");
bagPanel.addEventListener("click", async function(event) {
    if (event.target.closest(".bag-continue")) document.getElementById("close-cart").click();
    if (event.target.closest("#bag-sign-in")) {
        document.getElementById("close-cart").click();
        document.getElementById("account-button").click();
    }
    const button = event.target.closest(".bag-adjust");
    if (!button || button.disabled) return;
    const controls = button.parentElement.querySelectorAll("button");
    const states = Array.from(controls, b => b.disabled);
    controls.forEach(b => b.disabled = true);
    try {
        const body = new URLSearchParams({id: button.dataset.id, delta: button.dataset.delta});
        const response = await fetch("updateCartQuantity.php", {method:"POST", body});
        const data = await response.json();
        if (data.status !== "success") throw new Error(data.message || "Unable to update quantity.");
        document.getElementById("cart-count").textContent = "Bag (" + data.count + ")";
        document.getElementById("cart-count").click();
    } catch (error) {
        alert(error.message);
        controls.forEach((b,i) => b.disabled = states[i]);
    }
});
document.addEventListener("keydown", function(event) {
    if (event.key === "Escape" && !bagPanel.hidden && document.getElementById("account-panel").hidden) document.getElementById("close-cart").click();
});

const clientPanel = document.getElementById("account-panel");
const clientViews = ["profile-content", "orders-content", "wishlist-content", "saved-inspiration-content"].map(id => document.getElementById(id));
const clientBack = document.getElementById("account-back");
function resetClientViews() {
    clientViews.forEach(view => { if (!view.hidden) view.hidden = true; });
}
function syncClientView() {
    const active = clientViews.some(view => !view.hidden);
    clientPanel.classList.toggle("account-subview", active);
    if (clientBack.hidden !== !active) clientBack.hidden = !active;
}
new MutationObserver(syncClientView).observe(document.getElementById("logged-in-section"), {subtree:true, attributes:true, attributeFilter:["hidden"]});
clientBack.addEventListener("click", resetClientViews);
clientPanel.querySelectorAll(".account-menu button").forEach(button => button.addEventListener("click", resetClientViews, true));
document.getElementById("logout-button").addEventListener("click", resetClientViews);
document.getElementById("close-account").addEventListener("click", resetClientViews);
clientPanel.querySelectorAll(".account-password-toggle").forEach(button => {
    const field = button.previousElementSibling;
    button.addEventListener("click", () => {
        const visible = field.type === "password";
        field.type = visible ? "text" : "password";
        button.textContent = visible ? "Hide" : "Show";
        button.setAttribute("aria-pressed", String(visible));
    });
});
document.addEventListener("keydown", event => {
    if (event.key === "Escape" && !clientPanel.hidden) document.getElementById("close-account").click();
});

(() => {
    document.querySelectorAll(".kc-philosophy h2, .journal-copy h2, [data-scroll-reveal]").forEach(heading => {

    if (!heading || window.matchMedia(
        "(prefers-reduced-motion: reduce)"
    ).matches) return;

    const walker = document.createTreeWalker(
        heading,
        NodeFilter.SHOW_TEXT
    );

    const nodes = [];

    while (walker.nextNode()) {
        nodes.push(walker.currentNode);
    }

    nodes.forEach(node => {
        const fragment = document.createDocumentFragment();

        node.textContent.split(/(\s+)/).forEach(word => {
            if (!word) return;

            if (/^\s+$/.test(word)) {
                fragment.appendChild(document.createTextNode(word));
            } else {
                const span = document.createElement("span");
                span.className = "reveal-word";
                span.textContent = word;
                fragment.appendChild(span);
            }
        });

        node.replaceWith(fragment);
    });

    const words = heading.querySelectorAll(".reveal-word");

    function revealText() {
        if (!heading.getClientRects().length) return;

        const rect = heading.getBoundingClientRect();

        const progress = Math.max(0, Math.min(1,
            (window.innerHeight * 0.9 - rect.top)
            / (window.innerHeight * 0.45)
        ));

        words.forEach((word, index) => {
            const amount = Math.max(0, Math.min(1,
                progress * words.length - index
            ));

            word.style.setProperty(
                "--reveal-opacity",
                0.18 + amount * 0.82
            );
        });
    }

    let pending = false;

    function updateReveal() {
        if (pending) return;
        pending = true;

        requestAnimationFrame(() => {
            revealText();
            pending = false;
        });
    }

    window.addEventListener("scroll", updateReveal, {
        passive: true
    });

    window.addEventListener("resize", updateReveal);

    document.addEventListener("click", updateReveal);

    revealText();
    });
})();

