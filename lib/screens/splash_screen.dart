import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:ayjar2/screens/language_selection_screen.dart';
import 'package:ayjar2/home/main_screen.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:logger/logger.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final Logger _logger = Logger();

  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() {
    Future.delayed(const Duration(seconds: 3), _checkUserStatus);
  }

  Future<void> _checkUserStatus() async {
    if (!mounted) return;

    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _logger.i(
        "Kullanıcı oturum açmamış, Dil Seçim Ekranına yönlendiriliyor.",
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
      );
      return;
    }

    try {
      final ref = FirebaseDatabase.instance.ref(
        'users/${currentUser.uid}/role',
      );
      final snapshot = await ref.get();

      String role = 'user';
      if (snapshot.exists && snapshot.value != null) {
        role = snapshot.value.toString();
      }

      Widget nextScreen;
      if (role == 'center') {
        _logger.i("Kullanıcı rolü 'center', MainScreen'e yönlendiriliyor.");
        nextScreen = const MainScreen(); // CenterMainScreen yoksa
      } else {
        _logger.i("Kullanıcı rolü 'user', MainScreen'e yönlendiriliyor.");
        nextScreen = const MainScreen();
      }

      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => nextScreen));
    } catch (e) {
      _logger.e(
        "Kullanıcı rolü okunurken hata oluştu: $e. MainScreen'e yönlendiriliyor.",
      );
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/ayjar_logo.png',
              height: screenWidth * 0.35,
              width: screenWidth * 0.35,
            ),
            const SizedBox(height: 16),
            Text(
              'Ayjar',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.secondaryColor,
              ),
            ),
            const SizedBox(height: 8),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.secondaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
