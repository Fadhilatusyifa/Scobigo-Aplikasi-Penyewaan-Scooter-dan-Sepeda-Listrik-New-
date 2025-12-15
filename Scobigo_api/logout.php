<?php
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, 'Method not allowed');
}

$input = json_decode(file_get_contents('php://input'), true);
$token = isset($input['token']) ? trim($input['token']) : '';

if (empty($token)) {
    sendResponse(false, 'Token tidak valid');
}

$db = new Database();
$conn = $db->getConnection();

// Hapus session berdasarkan token
$stmt = $conn->prepare("DELETE FROM user_sessions WHERE token = ?");
$stmt->bind_param("s", $token);

if ($stmt->execute()) {
    $stmt->close();
    $db->close();
    sendResponse(true, 'Logout berhasil');
} else {
    sendResponse(false, 'Logout gagal');
}
?>