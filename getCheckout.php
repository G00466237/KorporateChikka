<?php
session_start();
require_once 'db.php';
require_once 'cartHelper.php';
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store');
if (!isset($_SESSION['user_id'])) { http_response_code(403); exit('Please sign in first.'); }
try { $cart = getCartData($conn); } catch (Throwable $e) { http_response_code(409); exit('Please review your shopping bag.'); }
if (!$cart['products'] && !$cart['bundles']) { http_response_code(409); exit('Your bag is empty.'); }
if (empty($_SESSION['checkout_token'])) $_SESSION['checkout_token'] = bin2hex(random_bytes(32));
function checkoutEscape($value) { return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8'); }
?>
<div class="checkout-layout">
<div>
<p class="eyebrow">SHOPPING BAG / CHECKOUT</p>
<h1>Checkout</h1>
<form id="checkout-form">
<input type="hidden" name="checkout_token" value="<?= checkoutEscape($_SESSION['checkout_token']) ?>">
<fieldset class="checkout-step"><legend>01 — Contact</legend>
<label>Email address<input type="email" name="email" autocomplete="email" maxlength="191" required></label></fieldset>
<fieldset class="checkout-step"><legend>02 — Delivery</legend>
<label>Full name<input name="full_name" autocomplete="name" maxlength="100" required></label>
<label>Street address<input name="address" autocomplete="street-address" maxlength="200" required></label>
<div class="checkout-fields"><label>Town / City<input name="city" autocomplete="address-level2" maxlength="100" required></label><label>Eircode<input name="eircode" autocomplete="postal-code" maxlength="8" required></label></div>
<p class="checkout-note">Ireland · Complimentary delivery</p></fieldset>
<fieldset class="checkout-step"><legend>03 — Payment</legend>
<label><input type="radio" name="payment" value="card" required> Card payment (simulated)</label>
<label><input type="radio" name="payment" value="delivery"> Cash on delivery (simulated)</label>
<p class="checkout-note">This is a demonstration checkout. No real payment is collected.</p></fieldset>
<p id="checkout-message" role="status"></p>
<button type="submit">Place order</button>
</form></div>
<aside class="checkout-order"><h2>Your order</h2>
<?php foreach (array_merge($cart['products'], $cart['bundles']) as $item): ?>
<div class="checkout-line"><img src="<?= checkoutEscape($item['image_url']) ?>" alt=""><div><?= checkoutEscape($item['name'] ?? $item['bundle_name']) ?><p><?= isset($item['colour']) ? checkoutEscape($item['colour'].' / '.$item['size']) : 'Curated look' ?></p><p>Quantity: <?= (int)$item['quantity'] ?></p></div><strong>€<?= number_format($item['subtotal'],2) ?></strong></div>
<?php endforeach; ?>
<div class="checkout-total"><span>Subtotal</span><span>€<?= number_format($cart['total'],2) ?></span></div>
<div class="checkout-total"><span>Delivery</span><span>Complimentary</span></div>
<div class="checkout-total checkout-grand"><strong>Total</strong><strong>€<?= number_format($cart['total'],2) ?></strong></div>
</aside></div>
