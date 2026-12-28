<?php

require_once "db.php";

header("Content-Type: application/json");
header("Cache-Control: no-store");

$result = $conn->query(
    "SELECT id, title, image_url, bundle_id
     FROM editorial_looks
     ORDER BY sort_order, id"
);

$looks = [];

while ($look = $result->fetch_assoc()) {
    $looks[] = $look;
}

echo json_encode([
    "status" => "success",
    "looks" => $looks
]);

$conn->close();