<?php

session_start();

header("Content-Type: application/json");

unset($_SESSION["user_id"]);
unset($_SESSION["username"]);

session_regenerate_id(true);

echo json_encode([
    "status" => "success"
]);

?>