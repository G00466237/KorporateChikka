
<?php

function getCartCount() {

    unset($_SESSION["cart"]);
    foreach ($_SESSION["bundle_cart"] ?? [] as $key => $entry) {
        if (!is_array($entry)) unset($_SESSION["bundle_cart"][$key]);
    }
    return array_sum($_SESSION["variant_cart"] ?? []) + count($_SESSION["bundle_cart"] ?? []);
}

function getCartData($conn) {

    $products = [];
    $bundles = [];
    $total = 0;
    $savings = 0;

    $stmt = $conn->prepare(
        "SELECT p.id, v.id AS variant_id, p.name, p.price,
                COALESCE(NULLIF(v.image_url, ''), p.image_url) AS image_url,
                v.colour, v.size, v.stock
         FROM product_variants v JOIN products p ON p.id = v.product_id
         WHERE v.id = ?"
    );

    foreach ($_SESSION["variant_cart"] ?? [] as $id => $quantity) {

        $id = (int) $id;
        $quantity = (int) $quantity;

        $stmt->bind_param("i", $id);
        $stmt->execute();

        $product = $stmt->get_result()->fetch_assoc();

        if (!$product || $quantity < 1) {
            throw new Exception("Product unavailable.");
        }

        $product["quantity"] = $quantity;
        $product["subtotal"] = $product["price"] * $quantity;

        $total += $product["subtotal"];
        $products[] = $product;
    }

    $stmt->close();

    $stmt = $conn->prepare(
        "SELECT bundles.*,
                (SELECT SUM(products.price * bundle_items.quantity)
                 FROM bundle_items
                 JOIN products ON products.id = bundle_items.product_id
                 WHERE bundle_items.bundle_id = bundles.id)
                 AS original_price
         FROM bundles
         WHERE bundles.id = ?"
    );

    foreach ($_SESSION["bundle_cart"] ?? [] as $key => $entry) {
        if (!is_array($entry)) continue;
        $id = (int) $entry["id"];
        $quantity = 1;

        $stmt->bind_param("i", $id);
        $stmt->execute();

        $bundle = $stmt->get_result()->fetch_assoc();

        if (!$bundle || $quantity < 1 ||
            $bundle["original_price"] === null ||
            $bundle["discount_price"] < 0 ||
            $bundle["discount_price"] > $bundle["original_price"]) {
            throw new Exception("Bundle unavailable.");
        }

        $bundle["quantity"] = $quantity;
        $bundle["cart_key"] = $key;
        $bundle["pieces"] = getBundlePieces($conn, $id, $entry["variants"]);

        $bundle["subtotal"] =
            $bundle["discount_price"] * $quantity;

        $bundle["savings"] =
            ($bundle["original_price"] - $bundle["discount_price"])
            * $quantity;

        $total += $bundle["subtotal"];
        $savings += $bundle["savings"];

        $bundles[] = $bundle;
    }

    $stmt->close();

    return [
        "products" => $products,
        "bundles" => $bundles,
        "total" => round($total, 2),
        "savings" => round($savings, 2)
    ];
}

function getBundlePieces($conn, $id, $selected) {
    $stmt = $conn->prepare("SELECT bi.product_id, bi.quantity, p.name FROM bundle_items bi JOIN products p ON p.id = bi.product_id WHERE bi.bundle_id = ?");
    $stmt->bind_param("i", $id);
    $stmt->execute();
    $items = $stmt->get_result();
    if (!$items->num_rows || count($selected) !== $items->num_rows) throw new DomainException("Select a colour and size for every piece.");
    $variantStmt = $conn->prepare("SELECT id AS variant_id, colour, size, stock FROM product_variants WHERE id = ? AND product_id = ?");
    $pieces = [];
    while ($item = $items->fetch_assoc()) {
        $pid = (int) $item["product_id"];
        $vid = filter_var($selected[$pid] ?? null, FILTER_VALIDATE_INT);
        if (!$vid || $vid < 1) throw new DomainException("Select a colour and size for every piece.");
        $variantStmt->bind_param("ii", $vid, $pid);
        $variantStmt->execute();
        $variant = $variantStmt->get_result()->fetch_assoc();
        if (!$variant || $item["quantity"] < 1) throw new DomainException("Invalid outfit selection.");
        $pieces[] = array_merge($item, $variant);
    }
    $stmt->close();
    $variantStmt->close();
    return $pieces;
}
function cartStockRequirements($cart) {
    $required = [];
    foreach ($cart["products"] as $product) {
        $id = (int) $product["variant_id"];
        $required[$id] = ($required[$id] ?? 0) + (int) $product["quantity"];
    }
    foreach ($cart["bundles"] as $bundle) {
        foreach ($bundle["pieces"] as $piece) {
            $id = (int) $piece["variant_id"];
            $required[$id] = ($required[$id] ?? 0) + (int) $piece["quantity"] * $bundle["quantity"];
        }
    }
    ksort($required);
    return $required;
}
