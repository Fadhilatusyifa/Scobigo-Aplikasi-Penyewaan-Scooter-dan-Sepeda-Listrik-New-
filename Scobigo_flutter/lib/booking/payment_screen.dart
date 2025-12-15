import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '/auth/auth_service.dart';
import '/beranda/beranda_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const PaymentScreen({super.key, required this.bookingData});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // DEBUG: Print semua data booking (hanya di debug mode)
      if (kDebugMode) {
        debugPrint('=== DEBUG BOOKING DATA ===');
        debugPrint('Raw bookingData: ${widget.bookingData}');
        debugPrint('Tanggal: ${widget.bookingData['tanggal']} (${widget.bookingData['tanggal'].runtimeType})');
        debugPrint('Paket: ${widget.bookingData['paket']} (${widget.bookingData['paket'].runtimeType})');
        debugPrint('Tipe: ${widget.bookingData['tipe']} (${widget.bookingData['tipe'].runtimeType})');
        debugPrint('Nomor: ${widget.bookingData['nomor']} (${widget.bookingData['nomor'].runtimeType})');
        debugPrint('Nama: ${widget.bookingData['nama']} (${widget.bookingData['nama'].runtimeType})');
        debugPrint('Telepon: ${widget.bookingData['telepon']} (${widget.bookingData['telepon'].runtimeType})');
        debugPrint('Harga: ${widget.bookingData['harga']} (${widget.bookingData['harga'].runtimeType})');
        debugPrint('========================');
      }

      // Konversi nomor ke int jika masih String
      int nomor;
      if (widget.bookingData['nomor'] is String) {
        nomor = int.parse(widget.bookingData['nomor'].toString());
      } else {
        nomor = widget.bookingData['nomor'] as int;
      }

      // Simpan booking ke database
      if (kDebugMode) {
        debugPrint('Calling createBooking...');
        debugPrint('Data being sent:');
        debugPrint('- tanggal: ${widget.bookingData['tanggal']}');
        debugPrint('- paket: ${widget.bookingData['paket']}');
        debugPrint('- tipe: ${widget.bookingData['tipe']}');
        debugPrint('- nomor: $nomor');
        debugPrint('- nama: ${widget.bookingData['nama']}');
        debugPrint('- telepon: ${widget.bookingData['telepon']}');
        debugPrint('- harga: ${widget.bookingData['harga']}');
        debugPrint('- jam_mulai: ${widget.bookingData['jam_mulai']}');
        debugPrint('- jam_selesai: ${widget.bookingData['jam_selesai']}');
      }
      
      final result = await AuthService.createBooking(
        tanggal: widget.bookingData['tanggal'].toString(),
        paket: widget.bookingData['paket'].toString(),
        tipe: widget.bookingData['tipe'].toString(),
        nomor: nomor,
        nama: widget.bookingData['nama'].toString(),
        telepon: widget.bookingData['telepon'].toString(),
        harga: widget.bookingData['harga'].toString(),
        jamMulai: widget.bookingData['jam_mulai'].toString(),
        jamSelesai: widget.bookingData['jam_selesai'].toString(),
      );

      if (kDebugMode) {
        debugPrint('Result: $result');
      }

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      if (result['success'] == true) {
        // Tampilkan dialog sukses
        if (!mounted) return;
        
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Color(0xFF009F9D), size: 28),
                SizedBox(width: 12),
                Text('Pembayaran Berhasil!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Booking Anda telah berhasil dibuat.'),
                const SizedBox(height: 12),
                Text(
                  'Kode Booking: ${result['data']['kode_booking']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF009F9D),
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Kembali ke beranda dengan tab Riwayat
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const BerandaScreen(initialIndex: 2),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF009F9D),
                  minimumSize: const Size(double.infinity, 45),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Lihat Riwayat'),
              ),
            ],
          ),
        );
      } else {
        // Tampilkan error
        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menyimpan booking'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      if (!mounted) return;

      // Tampilkan error detail
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: const Color(0xFF009F9D),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.payment,
              size: 100,
              color: Color(0xFF009F9D),
            ),
            const SizedBox(height: 20),
            const Text(
              'Konfirmasi Pembayaran',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Total: ${widget.bookingData['harga']}',
              style: const TextStyle(
                fontSize: 20,
                color: Color(0xFF009F9D),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF009F9D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Bayar Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}