
<?php

session_start();

require_once "db.php";

header("Content-Type: application/json");

$email = trim($_POST["email"] ?? "");
$password = $_POST["password"] ?? "";

if ($email === "" || $password === "") {
    echo json_encode([
        "status" => "error",
        "message" => "Please fill in all fields."
    ]);
    exit;
}

$stmt = $conn->prepare(
    "SELECT id, username, password FROM users WHERE email = ?"
);

$stmt->bind_param("s", $email);
$stmt->execute();

$result = $stmt->get_result();

$user = $result->fetch_assoc();

if ($user && password_verify($password, $user["password"])) {

    session_regenerate_id(true);

    $_SESSION["user_id"] = $user["id"];
    $_SESSION["username"] = $user["username"];

    echo json_encode([
        "status" => "success",
        "username" => $user["username"],
        "message" => "Logged in successfully."
    ]);

} else {

    echo json_encode([
        "status" => "error",
        "message" => "Incorrect email or password."
    ]);

}

$stmt->close();
$conn->close();

?>
