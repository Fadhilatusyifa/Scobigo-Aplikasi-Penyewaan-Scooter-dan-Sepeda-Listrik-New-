<?php
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, 'Method not allowed');
}

$input = json_decode(file_get_contents('php://input'), true);

$email = isset($input['email']) ? trim($input['email']) : '';
$password = isset($input['password']) ? $input['password'] : '';

// Validasi input
if (empty($email) || empty($password)) {
    sendResponse(false, 'Email dan password harus diisi');
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendResponse(false, 'Format email tidak valid');
}

$db = new Database();
$conn = $db->getConnection();

// Cari user berdasarkan email
$stmt = $conn->prepare("SELECT id, nama, email, password, no_telp, foto_profile, gopoin, membership FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    sendResponse(false, 'Email atau password salah');
}

$user = $result->fetch_assoc();

// Verifikasi password
if (!password_verify($password, $user['password'])) {
    sendResponse(false, 'Email atau password salah');
}

// Generate token untuk session
$token = bin2hex(random_bytes(32));
$device_info = isset($input['device_info']) ? $input['device_info'] : 'Unknown device';

// Simpan session
$stmt = $conn->prepare("INSERT INTO user_sessions (user_id, token, device_info) VALUES (?, ?, ?)");
$stmt->bind_param("iss", $user['id'], $token, $device_info);
$stmt->execute();

// Hapus password dari response
unset($user['password']);

// Tambahkan token ke response
$user['token'] = $token;

$stmt->close();
$db->close();

sendResponse(true, 'Login berhasil', $user);
?>