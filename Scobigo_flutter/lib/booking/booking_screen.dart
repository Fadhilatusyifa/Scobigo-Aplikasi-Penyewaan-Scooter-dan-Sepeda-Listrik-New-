// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'sewa_screen.dart';

class BookingScreen extends StatefulWidget {
  final String? selectedVehicle;
  
  const BookingScreen({super.key, this.selectedVehicle});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _selectedVehicle = 'Scooter';
  double _sliderPosition = 0.0;
  bool _isSwiped = false;

  @override
  void initState() {
    super.initState();
    // Gunakan kendaraan terpilih dari beranda jika ada
    if (widget.selectedVehicle != null) {
      _selectedVehicle = widget.selectedVehicle!;
    }
  }

  // Handle pergerakan slider
  void _onSliderUpdate(DragUpdateDetails details, String vehicleType) {
    final containerWidth = MediaQuery.of(context).size.width - 72;
    final newPosition = (_sliderPosition + details.delta.dx).clamp(0.0, containerWidth - 52 - 8);
    
    setState(() {
      _sliderPosition = newPosition;
    });

    // Navigasi ke halaman sewa jika slider sampai ujung
    if (newPosition >= containerWidth - 52 - 8 - 10) {
      setState(() {
        _isSwiped = true;
      });
      _navigateToSewa(vehicleType);
    }
  }

  // Reset slider jika tidak sampai ujung
  void _onSliderEnd(DragEndDetails details, String vehicleType) {
    if (!_isSwiped) {
      setState(() {
        _sliderPosition = 0.0;
      });
    }
  }

  // Navigasi ke halaman sewa
  void _navigateToSewa(String vehicleType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SewaScreen(vehicleType: vehicleType),
      ),
    ).then((_) {
      // Reset slider setelah kembali dari halaman sewa
      setState(() {
        _sliderPosition = 0.0;
        _isSwiped = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            // Header dengan background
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
                  children: const [
                    Text(
                      'Rental',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Sewa kendaraan Anda',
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

            // Body utama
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
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // Pilihan jenis kendaraan
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pilih Kendaraanmu',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D2D2D),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _buildVehicleButton(
                                  icon: Icons.electric_scooter,
                                  label: 'Scooter',
                                  isSelected: _selectedVehicle == 'Scooter',
                                  onTap: () {
                                    setState(() {
                                      _selectedVehicle = 'Scooter';
                                      _sliderPosition = 0.0;
                                      _isSwiped = false;
                                    });
                                  },
                                ),
                                const SizedBox(width: 12),
                                _buildVehicleButton(
                                  icon: Icons.electric_bike,
                                  label: 'Sepeda',
                                  isSelected: _selectedVehicle == 'Sepeda',
                                  onTap: () {
                                    setState(() {
                                      _selectedVehicle = 'Sepeda';
                                      _sliderPosition = 0.0;
                                      _isSwiped = false;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Daftar kendaraan berdasarkan pilihan
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _selectedVehicle == 'Sepeda'
                            ? Column(children: _buildBikeList())
                            : Column(children: _buildScooterList()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tombol pilihan jenis kendaraan
  Widget _buildVehicleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 49, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF009F9D) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFF009F9D),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF009F9D).withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF009F9D),
              size: 22,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF009F9D),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Daftar sepeda listrik
  List<Widget> _buildBikeList() {
    return [
      _buildVehicleCard(
        imagePath: 'assets/images/sepeda.png',
        name: 'Sepeda Listrik',
        vehicleType: 'Sepeda',
      ),
    ];
  }

  // Daftar scooter listrik
  List<Widget> _buildScooterList() {
    return [
      _buildVehicleCard(
        imagePath: 'assets/images/scooter.png',
        name: 'Scooter Listrik',
        vehicleType: 'Scooter',
      ),
    ];
  }

  // Card untuk menampilkan kendaraan
  Widget _buildVehicleCard({
    required String imagePath,
    required String name,
    required String vehicleType,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 327,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F7),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              // Tombol favorit
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    color: Color(0xFF009F9D),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),

          // Info kendaraan dan tombol sewa
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Center(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D2D2D),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),

                // Tombol geser untuk sewa
                _buildSwipeToRentButton(vehicleType: vehicleType),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tombol geser untuk melakukan penyewaan
  Widget _buildSwipeToRentButton({required String vehicleType}) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF009F9D).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Teks latar belakang
          const Center(
            child: Text(
              'Geser untuk sewa',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF009F9D),
              ),
            ),
          ),
          
          // Tombol slider yang bisa digeser
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            left: _sliderPosition,
            top: 4,
            bottom: 4,
            child: GestureDetector(
              onPanUpdate: (details) => _onSliderUpdate(details, vehicleType),
              onPanEnd: (details) => _onSliderEnd(details, vehicleType),
              child: Container(
                width: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF009F9D),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF009F9D).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}