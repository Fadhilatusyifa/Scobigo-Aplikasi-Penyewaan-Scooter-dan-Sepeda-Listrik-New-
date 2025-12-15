// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../booking/booking_screen.dart';
import '../riwayat/riwayat_screen.dart';
import '../profile/profile_screen.dart';
import '/auth/auth_service.dart';

class BerandaScreen extends StatefulWidget {
  final int? initialIndex;
  final String? selectedVehicle;
  
  const BerandaScreen({super.key, this.initialIndex, this.selectedVehicle});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _currentIndex = 0;
  String? _selectedVehicle;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _selectedVehicle = widget.selectedVehicle;
    
    // Inisialisasi screens
    _screens = [
      BerandaContent(onProfileTap: _navigateToProfile),
      BookingScreen(selectedVehicle: null),
      const RiwayatScreen(),
      const ProfileScreen(),
    ];
    
    if (widget.initialIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _currentIndex = widget.initialIndex!;
          _screens[1] = BookingScreen(selectedVehicle: _selectedVehicle);
        });
      });
    }
  }

  // Update screen booking dengan kendaraan terpilih
  void _updateBookingScreen(String vehicle) {
    setState(() {
      _selectedVehicle = vehicle;
      _currentIndex = 1;
      _screens[1] = BookingScreen(selectedVehicle: vehicle);
    });
  }

  // Navigasi ke halaman profile
  void _navigateToProfile() {
    setState(() {
      _currentIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    label: 'Beranda',
                    index: 0),
                _buildNavItem(
                    icon: Icons.electric_scooter_outlined,
                    activeIcon: Icons.electric_scooter,
                    label: 'Booking',
                    index: 1),
                _buildNavItem(
                    icon: Icons.history_outlined,
                    activeIcon: Icons.history,
                    label: 'Riwayat',
                    index: 2),
                _buildNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'Profile',
                    index: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget untuk item navigasi
  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF009F9D) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? Colors.white : const Color(0xFF2D2D2D),
              size: 24,
            ),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BerandaContent extends StatefulWidget {
  final VoidCallback onProfileTap;
  
  const BerandaContent({super.key, required this.onProfileTap});

  @override
  State<BerandaContent> createState() => _BerandaContentState();
}

class _BerandaContentState extends State<BerandaContent> {
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;
  
  // Data user
  String _userName = '';
  int _gopoin = 0;
  String _membership = 'Basic';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadUserData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Load data user dari SharedPreferences
  Future<void> _loadUserData() async {
    final userData = await AuthService.getUserData();
    if (userData != null && mounted) {
      setState(() {
        _userName = userData['nama'] ?? 'User';
        _gopoin = userData['gopoin'] ?? 0;
        _membership = userData['membership'] ?? 'Basic';
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Handle scroll event
  void _onScroll() {
    if (_scrollController.offset > 50 && !_isScrolled) {
      setState(() {
        _isScrolled = true;
      });
    } else if (_scrollController.offset <= 50 && _isScrolled) {
      setState(() {
        _isScrolled = false;
      });
    }
  }

  // Navigasi ke booking dengan kendaraan terpilih
  void _navigateToBooking(String vehicle, BuildContext context) {
    final berandaScreen = context.findAncestorStateOfType<_BerandaScreenState>();
    if (berandaScreen != null) {
      berandaScreen._updateBookingScreen(vehicle);
    }
  }

  // Get greeting based on time
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi';
    } else if (hour < 15) {
      return 'Selamat Siang';
    } else if (hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Stack(
          children: [
            // Konten utama yang bisa di-scroll
            SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  // Header background
                  Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 180,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/images/bg.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        height: 180,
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
                    ],
                  ),
                  
                  // Konten utama
                  Container(
                    color: const Color(0xFFF8F9FB),
                    child: Column(
                      children: [
                        // Card Scobigo dengan overlap
                        Transform.translate(
                          offset: const Offset(0, -80),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _buildScobigoCard(),
                          ),
                        ),
                        
                        // Konten setelah card
                        Transform.translate(
                          offset: const Offset(0, -40),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Section pilih kendaraan
                                const Text(
                                  'Pilih Kendaraanmu',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D2D2D),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Tombol pilihan kendaraan
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _navigateToBooking('Scooter', context),
                                      child: _buildVehicleButton(
                                        icon: Icons.electric_scooter,
                                        label: 'Scooter',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    GestureDetector(
                                      onTap: () => _navigateToBooking('Sepeda', context),
                                      child: _buildVehicleButton(
                                        icon: Icons.electric_bike,
                                        label: 'Sepeda',
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 30),

                                // Section promo
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Promo Spesial',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D2D2D),
                                      ),
                                    ),
                                    Text(
                                      'Lihat Semua',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF009F9D),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Card promo
                                SizedBox(
                                  height: 180,
                                  child: PageView(
                                    controller: _pageController,
                                    padEnds: false,
                                    pageSnapping: true,
                                    children: [
                                      _buildPromoCard(
                                        title: 'Diskon 20%',
                                        subtitle: 'Untuk pengguna baru',
                                        colors: const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                      ),
                                      _buildPromoCard(
                                        title: 'Cashback 15%',
                                        subtitle: 'Setiap hari Jumat',
                                        colors: const [Color(0xFFEC4899), Color(0xFFF43F5E)],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 30),

                                // Section tukar GoPoin
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Tukar GoPoin',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D2D2D),
                                      ),
                                    ),
                                    Text(
                                      'Lihat Semua',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF009F9D),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 25),

                                // Gambar GoPoin
                                SizedBox(
                                  height: 150,
                                  child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.asset(
                                          'assets/images/Gopoin1.png',
                                          height: 150,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.asset(
                                          'assets/images/Gopoin2.png',
                                          height: 150,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Navbar yang berubah saat scroll
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: _isScrolled ? Colors.white : Colors.transparent,
                boxShadow: _isScrolled
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getGreeting(),
                        style: TextStyle(
                          fontSize: 13,
                          color: _isScrolled ? const Color(0xFF666666) : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _isLoading
                          ? SizedBox(
                              width: 100,
                              height: 16,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            )
                          : Text(
                              _userName.toUpperCase(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _isScrolled ? const Color(0xFF2D2D2D) : Colors.white,
                              ),
                            ),
                    ],
                  ),
                  Row(
                    children: [
                      // Tombol notifikasi
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isScrolled 
                              ? const Color(0xFF009F9D).withOpacity(0.1)
                              : Colors.white.withOpacity(0.3),
                          border: Border.all(
                            color: _isScrolled
                                ? const Color(0xFF009F9D).withOpacity(0.3)
                                : Colors.white.withOpacity(0.6),
                          ),
                        ),
                        child: Icon(
                          Icons.notifications_none,
                          size: 24,
                          color: _isScrolled ? const Color(0xFF009F9D) : Colors.white,
                        ),
                      ),
                      // Tombol profile
                      GestureDetector(
                        onTap: widget.onProfileTap,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isScrolled
                                ? const Color(0xFF009F9D).withOpacity(0.1)
                                : Colors.white.withOpacity(0.3),
                            border: Border.all(
                              color: _isScrolled
                                  ? const Color(0xFF009F9D).withOpacity(0.3)
                                  : Colors.white.withOpacity(0.6),
                            ),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 24,
                            color: _isScrolled ? const Color(0xFF009F9D) : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget tombol kendaraan
  Widget _buildVehicleButton({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 49, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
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
            color: const Color(0xFF009F9D),
            size: 22,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF009F9D),
            ),
          ),
        ],
      ),
    );
  }

  // Widget card promo
  Widget _buildPromoCard({
    required String title,
    required String subtitle,
    required List<Color> colors,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      height: 210,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -10,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              right: 30,
              bottom: -30,
              child: Container(
                width: 100,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.95),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget card Scobigo
  Widget _buildScobigoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF009F9D).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/ScobiGo_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Scobigo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D2D2D),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: const Color(0xFFE0E0E0),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFA726),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Icon(
                      Icons.electric_scooter,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _isLoading
                      ? SizedBox(
                          width: 80,
                          height: 16,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        )
                      : RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$_gopoin',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE53935),
                                ),
                              ),
                              const TextSpan(
                                text: ' Gopoin',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D2D2D),
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
              _isLoading
                  ? SizedBox(
                      width: 60,
                      height: 28,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF009F9D).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF009F9D).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF009F9D),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _membership,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF009F9D),
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}