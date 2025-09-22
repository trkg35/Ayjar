// lib/screens/language_selection_screen.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ayjar2/theme/app_colors.dart';
import '../home/main_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  void _selectLanguage(BuildContext context, String langCode) {
    context.setLocale(Locale(langCode));
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // Ekran boyutunu al
    final double screenWidth = MediaQuery.of(context).size.width;

    // Logonun ve metinlerin konumunu ekranın üst yarısına taşı
    return Scaffold(
      backgroundColor: AppColors.backgroundColor, // Daha sıcak bir zemin rengi
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/ayjar_logo.png',
                // Logonun boyutunu ekran genişliğinin %40'ı olarak ayarla
                height: screenWidth * 0.4,
                width: screenWidth * 0.4,
              ),
              const SizedBox(height: 20),
              Text(
                'selectLanguage'.tr(),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 24, // Yazı boyutunu biraz büyüt
                  fontWeight: FontWeight.bold,
                  color: AppColors
                      .textColor, // Daha iyi okunabilirlik için koyu metin rengi
                ),
              ),
              const SizedBox(height: 40),
              // Bayraklar için daha modern bir tasarım
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _buildFlagButton(context, 'ky', 'assets/images/flags/ky.png'),
                  _buildFlagButton(context, 'tr', 'assets/images/flags/tr.png'),
                  _buildFlagButton(context, 'en', 'assets/images/flags/en.png'),
                  _buildFlagButton(context, 'ru', 'assets/images/flags/ru.png'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlagButton(
    BuildContext context,
    String langCode,
    String flagPath,
  ) {
    return InkWell(
      // Etkileşim için InkWell kullan
      onTap: () => _selectLanguage(context, langCode),
      borderRadius: BorderRadius.circular(10), // Yuvarlak kenarlar
      child: Container(
        width: 100, // Buton boyutunu büyüt
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.cardColor, // Daha belirgin bir arka plan
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            10,
          ), // Resim de yuvarlak kenarlı olsun
          child: Image.asset(flagPath, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
