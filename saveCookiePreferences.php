<?php
session_start();

header("Content-Type: application/json");
header("Cache-Control: no-store");

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode(["status" => "error"]);
    exit;
}

$personalisation = ($_POST["personalisation"] ?? "") === "1";

setcookie("kc_preferences", $personalisation ? "all" : "essential", [
    "expires" => time() + (180 * 24 * 60 * 60),
    "path" => "/",
    "secure" => !empty($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off",
    "httponly" => true,
    "samesite" => "Lax"
]);

if (!$personalisation) {
    unset($_SESSION["recently_viewed"]);
}

echo json_encode(["status" => "success"]);
?>