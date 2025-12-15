<?php
require_once 'config.php';

// Ambil data dari request
$json = file_get_contents('php://input');
$data = json_decode($json, true);

$email = isset($data['email']) ? trim($data['email']) : '';
$newPassword = isset($data['new_password']) ? trim($data['new_password']) : '';
$oldPassword = isset($data['old_password']) ? trim($data['old_password']) : null;

// Validasi input
if (empty($email) || empty($newPassword)) {
    sendResponse(false, 'Email dan password baru harus diisi');
}

// Validasi format email
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    sendResponse(false, 'Format email tidak valid');
}

// Validasi panjang password
if (strlen($newPassword) < 6) {
    sendResponse(false, 'Password minimal 6 karakter');
}

// Koneksi database
$db = new Database();
$conn = $db->getConnection();

try {
    // Cek apakah email ada di database (case-insensitive)
    $stmt = $conn->prepare("SELECT id, email, password FROM users WHERE LOWER(email) = LOWER(?)");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 0) {
        $stmt->close();
        $db->close();
        sendResponse(false, 'Email tidak terdaftar');
    }
    
    $user = $result->fetch_assoc();
    $userEmail = $user['email']; // Ambil email asli dari database
    $stmt->close();
    
    // Jika old_password dikirim, berarti ini request dari Change Password (butuh verifikasi)
    if ($oldPassword !== null) {
        // Verifikasi password lama
        if (!password_verify($oldPassword, $user['password'])) {
            $db->close();
            sendResponse(false, 'Password lama tidak sesuai');
        }
        
        // Validasi password baru tidak sama dengan password lama
        if ($oldPassword === $newPassword) {
            $db->close();
            sendResponse(false, 'Password baru harus berbeda dengan password lama');
        }
    }
    // Jika old_password tidak dikirim, berarti ini request dari Reset Password (tanpa verifikasi)
    
    // Hash password baru
    $hashedPassword = password_hash($newPassword, PASSWORD_DEFAULT);
    
    // Update password di database (gunakan email asli dari database)
    $updateStmt = $conn->prepare("UPDATE users SET password = ?, updated_at = CURRENT_TIMESTAMP WHERE LOWER(email) = LOWER(?)");
    $updateStmt->bind_param("ss", $hashedPassword, $userEmail);
    
    if ($updateStmt->execute()) {
        if ($updateStmt->affected_rows > 0) {
            $updateStmt->close();
            $db->close();
            sendResponse(true, 'Password berhasil diubah');
        } else {
            $updateStmt->close();
            $db->close();
            sendResponse(false, 'Gagal mengubah password');
        }
    } else {
        $updateStmt->close();
        $db->close();
        sendResponse(false, 'Terjadi kesalahan saat mengubah password');
    }
    
} catch(Exception $e) {
    $db->close();
    sendResponse(false, 'Terjadi kesalahan: ' . $e->getMessage());
}
?>