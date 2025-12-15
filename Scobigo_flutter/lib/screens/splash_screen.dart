import 'dart:math';
import 'package:flutter/material.dart';
import '/auth/auth_service.dart';
import '/auth/login_screen.dart';
import '/beranda/beranda_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _brandController;
  late AnimationController _zoomController;

  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _brandFade;
  late Animation<double> _brandScale;
  late Animation<double> _zoomAnimation;

  bool _showZoom = false;

  @override
  void initState() {
    super.initState();

    // Animasi untuk logo
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeIn);
    _logoScale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    // Animasi untuk brand text
    _brandController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _brandFade = CurvedAnimation(parent: _brandController, curve: Curves.easeIn);
    _brandScale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _brandController, curve: Curves.easeOutBack),
    );

    // Animasi zoom circle
    _zoomController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _zoomAnimation = Tween<double>(begin: 0.0, end: 3.0).animate(
      CurvedAnimation(parent: _zoomController, curve: Curves.easeInOutCubic),
    );

    _startSequence();
  }

  // Urutan animasi splash screen dengan pengecekan login
  Future<void> _startSequence() async {
    await _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    await _brandController.forward();
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;
    
    setState(() => _showZoom = true);
    await _zoomController.forward();

    if (!mounted) return;

    // Cek apakah user sudah login
    final userData = await AuthService.verifyToken();
    
    if (!mounted) return;
    
    if (userData != null) {
      // User sudah login, langsung ke Beranda
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const BerandaScreen(),
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } else {
      // User belum login, ke halaman Login
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const LoginScreen(),
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _brandController.dispose();
    _zoomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final diagonal = sqrt(size.width * size.width + size.height * size.height);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          // Konten utama (logo dan brand)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animasi logo
                ScaleTransition(
                  scale: _logoScale,
                  child: FadeTransition(
                    opacity: _logoFade,
                    child: Image.asset(
                      'assets/images/ScobiGo_logo.png',
                      width: 120,
                      height: 120,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                // Animasi brand text
                ScaleTransition(
                  scale: _brandScale,
                  child: FadeTransition(
                    opacity: _brandFade,
                    child: Image.asset(
                      'assets/images/ScobiGo.png',
                      width: 200,
                      height: 50,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Efek zoom circle transisi
          if (_showZoom)
            AnimatedBuilder(
              animation: _zoomAnimation,
              builder: (context, child) {
                return Align(
                  alignment: Alignment.center,
                  child: Transform.scale(
                    scale: _zoomAnimation.value,
                    child: Container(
                      width: diagonal,
                      height: diagonal,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF00BFA5),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}