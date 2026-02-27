import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../home/home_screen.dart'; // ወደ ሆም ገጽ ለመሄድ

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // 1. የአኒሜሽን ዝግጅት (ለ 2 ሰከንድ የሚቆይ)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();

    // 2. ከ 3 ሰከንድ በኋላ ወደ Home Screen እንዲዘዋወር ማድረግ
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // የሎጎው ምስል (assets/images/ ውስጥ መኖሩን አረጋግጥ)
              Image.asset(
                'assets/images/splash_logo.png',
                width: 150,
                errorBuilder: (context, error, stackTrace) {
                  // ምስሉ ካልተገኘ አይኮን እንዲያሳይ
                  return const Icon(Icons.agriculture, size: 100, color: Color(0xFF4CAF50));
                },
              ),
              const SizedBox(height: 20),
              Text(
                "Agri-Tech Ethiopia",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(height: 10),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}