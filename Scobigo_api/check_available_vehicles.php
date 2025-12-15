<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

include 'config.php';

$data = json_decode(file_get_contents('php://input'), true);

$tanggal = $data['tanggal'] ?? '';
$tipe = $data['tipe'] ?? '';
$jam_mulai = $data['jam_mulai'] ?? '';
$paket = $data['paket'] ?? '';

if (empty($tanggal) || empty($tipe) || empty($jam_mulai) || empty($paket)) {
    echo json_encode([
        'success' => false,
        'message' => 'Data tidak lengkap'
    ]);
    exit;
}

// Hitung durasi paket dalam menit
$durasi_menit = 0;
switch ($paket) {
    case '30 Menit':
        $durasi_menit = 30;
        break;
    case '1 Jam':
        $durasi_menit = 60;
        break;
    case '2 Jam':
        $durasi_menit = 120;
        break;
    case '3 Jam':
        $durasi_menit = 180;
        break;
    case '5 Jam':
        $durasi_menit = 300;
        break;
    case '10 Jam':
        $durasi_menit = 600;
        break;
}

// Hitung jam selesai
$jam_mulai_obj = new DateTime($jam_mulai);
$jam_selesai_obj = clone $jam_mulai_obj;
$jam_selesai_obj->add(new DateInterval('PT' . $durasi_menit . 'M'));
$jam_selesai = $jam_selesai_obj->format('H:i:s');

$db = new Database();
$conn = $db->getConnection();

try {
    // Ambil nomor kendaraan yang sudah dibooking dan bentrok dengan waktu yang dipilih
    // Booking bentrok jika: (jam_mulai_baru < jam_selesai_lama) AND (jam_selesai_baru > jam_mulai_lama)
    $stmt = $conn->prepare("
        SELECT nomor 
        FROM bookings 
        WHERE tanggal = ? 
        AND tipe = ? 
        AND status = 'aktif'
        AND (
            (? < jam_selesai AND ? > jam_mulai)
        )
    ");
    $stmt->bind_param("ssss", $tanggal, $tipe, $jam_mulai, $jam_selesai);
    $stmt->execute();
    $result = $stmt->get_result();
    
    $bookedNumbers = [];
    while ($row = $result->fetch_assoc()) {
        $bookedNumbers[] = (int)$row['nomor'];
    }
    $stmt->close();

    echo json_encode([
        'success' => true,
        'data' => [
            'booked_numbers' => $bookedNumbers
        ]
    ]);

    $db->close();

} catch (Exception $e) {
    echo json_encode([
        'success' => false,
        'message' => 'Terjadi kesalahan: ' . $e->getMessage()
    ]);
    $db->close();
}
?>