
<?php
session_start();

require_once "db.php";

header("Content-Type: application/json");

function respond($status, $message, $extra = []) {
    echo json_encode(array_merge([
        "status" => $status,
        "message" => $message
    ], $extra));
    exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    respond("error", "Invalid request.");
}

if (!isset($_SESSION["user_id"])) {
    respond("error", "Please sign in.");
}

$userId = $_SESSION["user_id"];

$username = trim($_POST["username"] ?? "");
$email = trim($_POST["email"] ?? "");
$currentPassword = $_POST["current_password"] ?? "";
$newPassword = $_POST["new_password"] ?? "";

if ($username === "" || strlen($username) > 50) {
    respond("error", "Please enter a valid username.");
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)
    || strlen($email) > 191) {
    respond("error", "Please enter a valid email.");
}

$stmt = $conn->prepare(
    "SELECT password FROM users WHERE id = ?"
);

$stmt->bind_param("i", $userId);
$stmt->execute();

$user = $stmt->get_result()->fetch_assoc();

$stmt->close();

if (!$user || !password_verify(
    $currentPassword,
    $user["password"]
)) {
    respond("error", "Your current password is incorrect.");
}

$password = $user["password"];

if ($newPassword !== "") {

    if (strlen($newPassword) < 8
        || strlen($newPassword) > 72) {
        respond("error", "Use a password of 8–72 bytes.");
    }

    $password = password_hash(
        $newPassword,
        PASSWORD_DEFAULT
    );
}

try {

    $stmt = $conn->prepare(
        "UPDATE users
         SET username = ?, email = ?, password = ?
         WHERE id = ?"
    );

    $stmt->bind_param(
        "sssi",
        $username,
        $email,
        $password,
        $userId
    );

    if (!$stmt->execute()) {

        if ($stmt->errno === 1062) {
            respond("error", "Username or email already in use.");
        }

        respond("error", "Unable to update your profile.");
    }

    $_SESSION["username"] = $username;

    respond("success", "Your profile has been updated.", [
        "username" => $username
    ]);

} catch (mysqli_sql_exception $error) {

    if ($error->getCode() === 1062) {
        respond("error", "Username or email already in use.");
    }

    respond("error", "Unable to update your profile.");
}
?>
