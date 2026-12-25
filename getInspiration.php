<?php
session_start();
require_once "db.php";
header("Content-Type: application/json; charset=UTF-8");
header("Cache-Control: no-store");
$user = (int) ($_SESSION["user_id"] ?? 0);
if (empty($_SESSION["inspiration_token"])) {
    $_SESSION["inspiration_token"] = bin2hex(random_bytes(32));
}
$stmt = $conn->prepare("SELECT i.id, i.image_url, (s.user_id IS NOT NULL) AS saved FROM inspiration_images i LEFT JOIN saved_inspiration s ON s.inspiration_id=i.id AND s.user_id=? ORDER BY i.sort_order");
$stmt->bind_param("i", $user);
$stmt->execute();
$items = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
echo json_encode(["items"=>$items,"token"=>$_SESSION["inspiration_token"],"loggedIn"=>$user>0]);
