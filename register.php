
<?php

require_once "db.php";

header("Content-Type: application/json");

$username = trim($_POST["username"] ?? "");
$email = trim($_POST["email"] ?? "");
$password = $_POST["password"] ?? "";

// Validate user input
if ($username === "" || $email === "" || $password === "") {
    echo json_encode([
        "status" => "error",
        "message" => "Please fill in all fields."
    ]);
    exit;
}

if (strlen($username) > 50 || strlen($email) > 191) {
    echo json_encode([
        "status" => "error",
        "message" => "Username or email is too long."
    ]);
    exit;
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    echo json_encode([
        "status" => "error",
        "message" => "Please enter a valid email address."
    ]);
    exit;
}

if (strlen($password) < 8 || strlen($password) > 72) {
    echo json_encode([
        "status" => "error",
        "message" => "Password must be between 8 and 72 bytes."
    ]);
    exit;
}

// Check whether account already exists
$stmt = $conn->prepare(
    "SELECT id FROM users WHERE email = ? OR username = ?"
);

$stmt->bind_param("ss", $email, $username);
$stmt->execute();

$result = $stmt->get_result();

if ($result->num_rows > 0) {
    echo json_encode([
        "status" => "error",
        "message" => "Username or email already exists."
    ]);
    exit;
}

$stmt->close();

// Hash the password
$hashedPassword = password_hash($password, PASSWORD_DEFAULT);

// sore the new user
$stmt = $conn->prepare(
    "INSERT INTO users (username, email, password)
     VALUES (?, ?, ?)"
);

$stmt->bind_param("sss", $username, $email, $hashedPassword);

try {
    if (!$stmt->execute()) {
        throw new Exception("Registration failed.");
    }

    echo json_encode([
        "status" => "success",
        "message" => "Account created successfully."
    ]);

} catch (Exception $error) {

    echo json_encode([
        "status" => "error",
        "message" => "Unable to create account."
    ]);
}

$stmt->close();
$conn->close();

?>
