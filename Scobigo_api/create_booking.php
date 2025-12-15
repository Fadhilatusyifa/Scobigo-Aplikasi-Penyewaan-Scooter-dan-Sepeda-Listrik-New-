<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

include 'config.php';

$data = json_decode(file_get_contents('php://input'), true);

$token = $data['token'] ?? '';
$tanggal = $data['tanggal'] ?? '';
$paket = $data['paket'] ?? '';
$tipe = $data['tipe'] ?? '';
$nomor = $data['nomor'] ?? '';
$nama = $data['nama'] ?? '';
$telepon = $data['telepon'] ?? '';
$harga = $data['harga'] ?? '';
$jam_mulai = $data['jam_mulai'] ?? '';
$jam_selesai = $data['jam_selesai'] ?? '';

if (empty($token) || empty($tanggal) || empty($paket) || empty($tipe) || empty($nomor) || empty($nama) || empty($telepon) || empty($harga) || empty($jam_mulai) || empty($jam_selesai)) {
    echo json_encode([
        'success' => false,
        'message' => 'Data tidak lengkap'
    ]);
    exit;
}

$db = new Database();
$conn = $db->getConnection();

try {
    // Verifikasi token dari tabel user_sessions dan dapatkan user_id
    $stmt = $conn->prepare("SELECT user_id FROM user_sessions WHERE token = ? AND last_activity > DATE_SUB(NOW(), INTERVAL 30 DAY)");
    $stmt->bind_param("s", $token);
    $stmt->execute();
    $result = $stmt->get_result();
    $session = $result->fetch_assoc();

    if (!$session) {
        echo json_encode([
            'success' => false,
            'message' => 'Token tidak valid atau sudah kadaluarsa'
        ]);
        $stmt->close();
        $db->close();
        exit;
    }

    $user_id = $session['user_id'];
    $stmt->close();

    // Generate kode booking unik
    $kode_booking = 'BK' . date('YmdHis') . rand(100, 999);

    // Insert booking ke database
    $stmt = $conn->prepare("
        INSERT INTO bookings (user_id, kode_booking, tanggal, jam_mulai, jam_selesai, paket, tipe, nomor, nama, telepon, harga, status, created_at) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'aktif', NOW())
    ");
    $stmt->bind_param("issssssssss", $user_id, $kode_booking, $tanggal, $jam_mulai, $jam_selesai, $paket, $tipe, $nomor, $nama, $telepon, $harga);
    
    if ($stmt->execute()) {
        $booking_id = $conn->insert_id;
        $stmt->close();

        // Update last_activity di user_sessions
        $stmt = $conn->prepare("UPDATE user_sessions SET last_activity = NOW() WHERE token = ?");
        $stmt->bind_param("s", $token);
        $stmt->execute();
        $stmt->close();

        echo json_encode([
            'success' => true,
            'message' => 'Booking berhasil dibuat',
            'data' => [
                'booking_id' => $booking_id,
                'kode_booking' => $kode_booking
            ]
        ]);
    } else {
        throw new Exception($stmt->error);
    }

    $db->close();

} catch (Exception $e) {
    echo json_encode([
        'success' => false,
        'message' => 'Terjadi kesalahan: ' . $e->getMessage()
    ]);
    $db->close();
}
?>