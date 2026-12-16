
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

document.getElementById("product-grid")
    .addEventListener("click", async function (event) {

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