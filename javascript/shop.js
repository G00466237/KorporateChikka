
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
