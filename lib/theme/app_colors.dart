// lib/theme/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  // Logonun ana renklerinden esinlenerek oluşturulan yeni renkler
  static const Color primaryColor = Color(
    0xFF163E75,
  ); // Koyu Mavi (Güven ve derinlik)
  static const Color secondaryColor = Color(
    0xFF238E9F,
  ); // Turkuaz (Modernlik ve ferahlık)
  static const Color accentColor = Color(
    0xFFC72863,
  ); // Fuşya / Koyu Pembe (Canlılık ve enerji)

  // Arka plan ve metin renkleri
  static const Color backgroundColor = Color(
    0xFFFAFAFA,
  ); // Hafif kırık beyaz (Daha sıcak bir zemin)
  static const Color textColor = Color(
    0xFF292929,
  ); // Neredeyse Siyah (Yüksek okunaklılık)
  static const Color cardColor = Color(0xFFFFFFFF); // Kartlar için saf beyaz
  static const Color dividerColor = Color(
    0xFFEFEFEF,
  ); // Daha açık bir bölücü rengi

  // Özel renkler (Logonun renkleriyle uyumlu hale getirildi)
  static const Color dangerColor = Color(0xFFE04545); // Kırmızı (SOS)
  static const Color successColor = Color(0xFF5CB85C); // Yeşil (Başarı)
  static const Color warningColor = Color(0xFFF0AD4E); // Turuncu (Uyarı)
}
