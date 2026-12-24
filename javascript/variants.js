
function renderProductVariants(variants, image, product, family = [], updateGallery = null) {

    const section = document.createElement("div");
    section.className = "product-variants";

    if (!variants.length) return section;

    let selectedColour = variants[0].colour;
    let selectedSize = null;
    let quantity = 1;

    const colours = family.length ? family : [...new Set(variants.map(variant => variant.colour))].map(colour => variants.find(v => v.colour === colour));

    function render() {

        section.replaceChildren();

        const colourLabel = document.createElement("p");
        colourLabel.textContent = "Colour: " + selectedColour;

        const swatches = document.createElement("div");
        swatches.className = "colour-swatches";

        colours.forEach(function (variant) {
            const colour = variant.colour;

            const button = document.createElement("button");

            button.type = "button";
            button.className = "colour-swatch";
            button.style.backgroundColor = variant.colour_hex;
            button.title = colour;
            button.setAttribute("aria-label", colour);
            button.setAttribute(
                "aria-pressed",
                String(colour === selectedColour)
            );

            if (colour === selectedColour) {
                button.classList.add("selected");
            }

            button.addEventListener("click", function () {

                if (family.length && Number(variant.id) !== Number(product.id)) {
                    openProduct(variant.id);
                    return;
                }
                selectedColour = colour;
                selectedSize = null;
                quantity = 1;

                if (updateGallery) updateGallery(variant.image_url || product.image_url);
                else image.src = variant.image_url || product.image_url;

                render();

            });

            swatches.appendChild(button);

        });

        const sizeLabel = document.createElement("p");

        sizeLabel.textContent = selectedSize
            ? "Size: " + selectedSize
            : "Select Size";

        const sizes = document.createElement("div");
        sizes.className = "size-options";

        variants.filter(
            item => item.colour === selectedColour
        ).forEach(function (variant) {

            const button = document.createElement("button");

            button.type = "button";
            button.className = "size-option";
            button.textContent = variant.size;
            button.disabled = Number(variant.stock) === 0;

            button.setAttribute(
                "aria-pressed",
                String(selectedSize === variant.size)
            );

            if (selectedSize === variant.size) {
                button.classList.add("selected");
            }

            button.addEventListener("click", function () {

                selectedSize = variant.size;
                quantity = 1;

                render();

            });

            sizes.appendChild(button);

        });

        const selectedVariant = variants.find(
            item => item.colour === selectedColour
                && item.size === selectedSize
        );

        const stock = selectedVariant
            ? Number(selectedVariant.stock)
            : 0;

        const quantityLabel = document.createElement("p");
        quantityLabel.textContent = "Quantity";

        const quantityControl = document.createElement("div");
        quantityControl.className = "quantity-control";

        const minus = document.createElement("button");
        minus.type = "button";
        minus.textContent = "−";
        minus.disabled = quantity <= 1;

        const amount = document.createElement("span");
        amount.textContent = quantity;

        const plus = document.createElement("button");
        plus.type = "button";
        plus.textContent = "+";
        plus.disabled = quantity >= stock;

        minus.addEventListener("click", function () {
            quantity--;
            render();
        });

        plus.addEventListener("click", function () {
            quantity++;
            render();
        });

        quantityControl.append(minus, amount, plus);

        const availability = document.createElement("p");
        availability.className = "stock-status";

        if (!selectedVariant) {

            availability.textContent = "Please select a size";
            availability.style.color = "#777";

        } else if (stock <= 3) {

            availability.textContent = "Only " + stock + " left";
            availability.style.color = "#a36b27";

        } else {

            availability.textContent = "In stock";
            availability.style.color = "#387448";

        }

        section.dataset.variantId = selectedVariant
            ? selectedVariant.id
            : "";

        section.dataset.quantity = quantity;

        section.append(
            colourLabel,
            swatches,
            sizeLabel,
            sizes,
            quantityLabel,
            quantityControl,
            availability
        );

    }

    render();

    return section;

}
