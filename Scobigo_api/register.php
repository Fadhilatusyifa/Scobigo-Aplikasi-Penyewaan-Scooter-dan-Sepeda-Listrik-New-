<?php
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, 'Method not allowed');
}

$input = json_decode(file_get_contents('php://input'), true);

$nama = isset($input['nama']) ? trim($input['nama']) : '';
$email = isset($input['email']) ? trim($input['email']) : '';
$password = isset($input['password']) ? $input['password'] : '';
$no_telp = isset($input['no_telp']) ? trim($input['no_telp']) : '';

// Validasi input
if (empty($nama) || empty($email) || empty($password)) {
    sendResponse(false, 'Nama, email, dan password harus diisi');
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendResponse(false, 'Format email tidak valid');
}

if (strlen($password) < 6) {
    sendResponse(false, 'Password minimal 6 karakter');
}

if (!empty($no_telp)) {
    if (!preg_match('/^[0-9]{10,15}$/', $no_telp)) {
        sendResponse(false, 'Format nomor telepon tidak valid');
    }
}

$db = new Database();
$conn = $db->getConnection();

// Cek apakah email sudah terdaftar
$stmt = $conn->prepare("SELECT id FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    sendResponse(false, 'Email sudah terdaftar');
}

// Hash password
$hashed_password = password_hash($password, PASSWORD_DEFAULT);

// Insert user baru
$stmt = $conn->prepare("INSERT INTO users (nama, email, password, no_telp) VALUES (?, ?, ?, ?)");
$stmt->bind_param("ssss", $nama, $email, $hashed_password, $no_telp);

if ($stmt->execute()) {
    $user_id = $stmt->insert_id;
    
    // Generate token untuk auto login setelah register
    $token = bin2hex(random_bytes(32));
    $device_info = isset($input['device_info']) ? $input['device_info'] : 'Unknown device';
    
    $stmt = $conn->prepare("INSERT INTO user_sessions (user_id, token, device_info) VALUES (?, ?, ?)");
    $stmt->bind_param("iss", $user_id, $token, $device_info);
    $stmt->execute();
    
    $user_data = [
        'id' => $user_id,
        'nama' => $nama,
        'email' => $email,
        'no_telp' => $no_telp,
        'foto_profile' => 'default_profile.png',
        'gopoin' => 0,
        'membership' => 'Basic',
        'token' => $token
    ];
    
    $stmt->close();
    $db->close();
    
    sendResponse(true, 'Registrasi berhasil', $user_data);
} else {
    sendResponse(false, 'Registrasi gagal, silakan coba lagi');
}
?>