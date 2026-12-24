<?php
session_start();

require_once "db.php";

header("Content-Type: application/json");
header("Cache-Control: no-store");

if (!isset($_SESSION["user_id"])) {
    echo json_encode(["status" => "error"]);
    exit;
}

$stmt = $conn->prepare(
    "SELECT username, email, created_at
     FROM users WHERE id = ?"
);

$stmt->bind_param("i", $_SESSION["user_id"]);
$stmt->execute();

$profile = $stmt->get_result()->fetch_assoc();

echo json_encode([
    "status" => $profile ? "success" : "error",
    "profile" => $profile
]);

$stmt->close();
$conn->close();
?>