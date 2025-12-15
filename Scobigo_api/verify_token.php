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

// Verifikasi token dan ambil data user
$stmt = $conn->prepare("
    SELECT u.id, u.nama, u.email, u.no_telp, u.foto_profile, u.gopoin, u.membership 
    FROM users u 
    INNER JOIN user_sessions s ON u.id = s.user_id 
    WHERE s.token = ?
");
$stmt->bind_param("s", $token);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    sendResponse(false, 'Token tidak valid atau sudah expired');
}

$user = $result->fetch_assoc();
$user['token'] = $token;

// Update last activity
$stmt = $conn->prepare("UPDATE user_sessions SET last_activity = NOW() WHERE token = ?");
$stmt->bind_param("s", $token);
$stmt->execute();

$stmt->close();
$db->close();

sendResponse(true, 'Token valid', $user);
?>