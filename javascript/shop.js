console.log("Shop JS loaded");
let selectedTag = "All";

async function loadProducts() {

    const search = document.getElementById("search").value;

    const url = "getProducts.php?tag="
        + encodeURIComponent(selectedTag)
        + "&search="
        + encodeURIComponent(search);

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

    const formData = new FormData();
    formData.append("id", button.dataset.id);

    try {
        const response = await fetch("addToCart.php", {
            method: "POST",
            body: formData
        });

        const data = await response.json();

        if (data.status === "success") {
            document.getElementById("cart-count")
                .textContent = "Bag (" + data.count + ")";

            button.textContent = "Added to Basket";
        } else {
            alert("Unable to add product.");
        }
    } catch (error) {
        alert("Something went wrong.");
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


document.getElementById("product-grid")
    .addEventListener("click", async function (event) {

    const product = event.target.closest(".view-product");

    if (!product) return;

    console.log("Product clicked:", product.dataset.id);

    try {

        const response = await fetch(
            "getProduct.php?id=" + encodeURIComponent(product.dataset.id)
        );

        const data = await response.json();

        if (data.status === "success") {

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
            price.textContent = "€" + item.price;

           const button = document.createElement("button");

button.className = "add-to-cart";
button.dataset.id = item.id;
button.textContent = "Add to Basket";

details.append(image, name, description, price, button);

            document.getElementById("product-panel")
                .hidden = false;
        }

    } catch (error) {
        console.error(error);
    }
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
                .textContent = "Welcome, " + data.username;

            document.getElementById("account-button")
                .textContent = data.username;

            showAccountSection("logged-in");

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
        }

    } catch (error) {

        console.error(error);
    }

});
