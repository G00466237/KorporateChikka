<?php
session_start();
require_once "db.php";
header("Content-Type: application/json; charset=UTF-8");
header("Cache-Control: no-store");
$user = (int) ($_SESSION["user_id"] ?? 0);
if (!$user) { echo json_encode(["status"=>"login_required"]); exit; }
$id = filter_input(INPUT_POST,"id",FILTER_VALIDATE_INT);
$save = $_POST["save"] ?? "";
$token = $_POST["token"] ?? "";
if ($_SERVER["REQUEST_METHOD"] !== "POST" || !$id || !in_array($save,["0","1"],true) || !is_string($token) || empty($_SESSION["inspiration_token"]) || !hash_equals($_SESSION["inspiration_token"],$token)) {
    http_response_code(400); echo json_encode(["status"=>"error"]); exit;
}
$stmt = $conn->prepare("SELECT id FROM inspiration_images WHERE id=?");
$stmt->bind_param("i",$id); $stmt->execute();
if (!$stmt->get_result()->num_rows) { http_response_code(404); echo json_encode(["status"=>"error"]); exit; }
$stmt = $conn->prepare($save === "1" ? "INSERT INTO saved_inspiration (user_id,inspiration_id) VALUES (?,?) ON DUPLICATE KEY UPDATE inspiration_id=VALUES(inspiration_id)" : "DELETE FROM saved_inspiration WHERE user_id=? AND inspiration_id=?");
$stmt->bind_param("ii",$user,$id); $stmt->execute();
echo json_encode(["status"=>"success"]);
