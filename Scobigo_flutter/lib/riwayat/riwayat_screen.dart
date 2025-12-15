// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:project/beranda/beranda_screen.dart';
import 'package:project/riwayat/detail.dart';
import '/auth/auth_service.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  int _selectedCategory = 0; // 0: Semua, 1: Scooter, 2: Sepeda
  final List<String> categories = ['Semua', 'Scooter', 'Sepeda'];
  List<Map<String, dynamic>> _allBookings = [];
  bool _isLoading = true;

  // Warna yang digunakan
  final Color electricMint = const Color(0xFF2EE6A8);
  final Color teal = const Color(0xFF009F9D);
  final Color softWhite = const Color(0xFFF8F9FA);
  final Color charcoalGrey = const Color(0xFF2D2D2D);

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  // Load bookings dari database
  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
    });

    final result = await AuthService.getBookings();

    if (mounted) {
      if (result['success']) {
        setState(() {
          _allBookings = List<Map<String, dynamic>>.from(result['data']);
          _isLoading = false;
        });
      } else {
        setState(() {
          _allBookings = [];
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal memuat data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Widget untuk item kategori
  Widget _buildCategoryItem(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isSelected ? teal : Colors.grey.shade300,
          width: isSelected ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isSelected ? teal : Colors.grey.shade700,
        ),
      ),
    );
  }

  // Method untuk mendapatkan teks berdasarkan kategori
  String _getCategoryText() {
    switch (_selectedCategory) {
      case 1: // Scooter
        return 'scooter listrik';
      case 2: // Sepeda
        return 'sepeda listrik';
      default: // Semua
        return 'scooter atau sepeda listrik';
    }
  }

  // Get filtered riwayat berdasarkan kategori
  List<Map<String, dynamic>> get _filteredRiwayat {
    final kategori = categories[_selectedCategory];
    if (kategori == 'Semua') {
      return _allBookings;
    } else {
      return _allBookings
          .where((booking) => booking['tipe'] == kategori)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final riwayatList = _filteredRiwayat;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header dengan background image
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: double.infinity,
                  height: 130,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/bg.jpg'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: 130,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.1),
                        Colors.black.withOpacity(0.07),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Penyewaan Saya',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: softWhite,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kelola penyewaan kendaraan Anda',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Body yang menimpa header
            Expanded(
              child: Container(
                transform: Matrix4.translationValues(0, -20, 0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF009F9D),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadBookings,
                        color: teal,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              const SizedBox(height: 30),

                              // Judul Cek Penyewaan
                              Container(
                                width: double.infinity,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  'Cek Penyewaan',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: charcoalGrey,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 15),

                              // Tab Kategori
                              Container(
                                height: 50,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: categories.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _selectedCategory = index;
                                          });
                                        },
                                        child: _buildCategoryItem(
                                          categories[index],
                                          _selectedCategory == index,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Button Sewa Sekarang
                              Container(
                                width: double.infinity,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      // Navigasi ke BerandaScreen dengan tab Booking
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const BerandaScreen(
                                                  initialIndex: 1),
                                        ),
                                        (route) => false,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: teal,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text(
                                      'Sewa Sekarang',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 25),

                              // Konten utama (riwayat atau empty state)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: riwayatList.isEmpty
                                    ? _buildEmptyState()
                                    : _buildRiwayatList(riwayatList),
                              ),

                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk state kosong
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/list.png',
              width: 220,
              height: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Penyewaan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: charcoalGrey,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Mulai sewa ${_getCategoryText()} \nuntuk melihat riwayat di sini',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk daftar riwayat
  Widget _buildRiwayatList(List<Map<String, dynamic>> riwayatList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: Text(
            'Penyewaan Saya',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: charcoalGrey,
            ),
          ),
        ),
        Column(
          children: riwayatList
              .map((pesanan) => _buildRiwayatCard(pesanan))
              .toList(),
        ),
      ],
    );
  }

  // Widget untuk card riwayat
  Widget _buildRiwayatCard(Map<String, dynamic> pesanan) {
    // Tentukan icon berdasarkan tipe kendaraan
    IconData iconData;
    if (pesanan['tipe'] == 'Scooter') {
      iconData = Icons.electric_scooter;
    } else if (pesanan['tipe'] == 'Sepeda') {
      iconData = Icons.electric_bike;
    } else {
      iconData = Icons.two_wheeler;
    }

    // Handle data yang mungkin null
    final nama = pesanan['nama'] ?? 'Nama Penyewa';
    final paket = pesanan['paket'] ?? 'Paket';
    final nomor = pesanan['nomor']?.toString() ?? 'No. Kendaraan';
    final tanggal = pesanan['tanggal'] ?? 'Tanggal';
    final harga = pesanan['harga'] ?? '\$0.00';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailPenyewaanScreen(pesanan: pesanan),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: teal.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: teal.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.grey.shade100,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Baris pertama: Icon + Nama Kendaraan & No + Tanggal
              Row(
                children: [
                  // Icon kendaraan
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [electricMint, teal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      iconData,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nama kendaraan & No
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pesanan['tipe'] ?? 'Kendaraan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: charcoalGrey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'No. $nomor',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tanggal
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [electricMint, teal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tanggal,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              // Garis pemisah
              const SizedBox(height: 12),
              Container(
                height: 1,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),

              // Baris kedua: Nama penyewa & Paket + Harga
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Bagian kiri: Nama penyewa dan paket
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nama,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          paket,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Total harga
                  Text(
                    harga,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: teal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}