// lib/widgets/sos_button.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:ayjar2/services/location_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_database/firebase_database.dart';

final logger = Logger();

class SosButton extends StatefulWidget {
  const SosButton({super.key});

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton> {
  DateTime? _lastTap;

  void _handleTap() async {
    DateTime now = DateTime.now();

    // 1️⃣ Çift tıklama kontrolü
    if (_lastTap == null ||
        now.difference(_lastTap!) > const Duration(seconds: 1)) {
      _lastTap = now;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'sosTapAgain'.tr(),
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          // Tema renklerine uygun SnackBar
          backgroundColor: AppColors.secondaryColor,
        ),
      );
      return;
    }

    _lastTap = null;

    // 2️⃣ Kullanıcı onayı
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardColor, // Tema rengi
        title: Text(
          'sosConfirmTitle'.tr(),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            color: AppColors.textColor, // Tema rengi
          ),
        ),
        content: Text(
          'sosConfirmMessage'.tr(),
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textColor, // Tema rengi
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'no'.tr(),
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.dangerColor, // Danger rengi
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'yes'.tr(),
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.dangerColor, // Danger rengi
              ),
            ),
          ),
        ],
      ),
    );

    // 3️⃣ Onaya göre işlem
    if (confirmed == true) {
      await _sendAlert();
    } else if (confirmed == false) {
      await _sendCancelledAlert();
    }
  }

  Future<void> _sendAlert() async {
    Position? position = await getCurrentLocation();
    if (position != null) {
      logger.i('SOS gönderildi: ${position.latitude}, ${position.longitude}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'sosSent'.tr(),
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          // Tema rengine uygun SnackBar
          backgroundColor: AppColors.successColor,
        ),
      );

      // 🔹 AyjarMerkez’e gönder
      await _sendToAyjarMerkez(position);

      // 🔹 Trusted Contacts’a WhatsApp
      await _sendWhatsAppToTrustedContacts(position);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'sosFailed'.tr(),
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
          // Tema rengine uygun SnackBar
          backgroundColor: AppColors.dangerColor,
        ),
      );
    }
  }

  Future<void> _sendCancelledAlert() async {
    Position? position = await getCurrentLocation();
    if (position != null) {
      logger.i(
        'SOS iptali bildirildi: ${position.latitude}, ${position.longitude}',
      );
    }
  }

  Future<void> _sendToAyjarMerkez(Position pos) async {
    try {
      final userInfo = await _getUserInfo();
      final payload = {
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'timestamp': DateTime.now().toIso8601String(),
        'user': userInfo,
      };

      final ref = FirebaseDatabase.instance.ref('sos_alerts');
      await ref.push().set(payload);

      logger.i('AyjarMerkez bildirimi başarıyla gönderildi.');
    } catch (e) {
      logger.e('AyjarMerkez gönderim hatası: $e');
    }
  }

  Future<Map<String, String>> _getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'fullName': prefs.getString('fullName') ?? 'Bilinmiyor',
      'phone': prefs.getString('phone') ?? 'Bilinmiyor',
      'citizenship': prefs.getString('citizenship') ?? 'Bilinmiyor',
      'email': prefs.getString('email') ?? 'Bilinmiyor',
    };
  }

  Future<void> _sendWhatsAppToTrustedContacts(Position pos) async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getStringList('trusted_contacts') ?? [];

    for (var contactStr in contactsJson) {
      final contact = Map<String, String>.from(jsonDecode(contactStr));
      final phone = contact['phone'];
      if (phone != null) {
        final message = Uri.encodeComponent(
          'Merhaba, ${contact['name']}, kullanıcı tehlikede! Konum: https://maps.google.com/?q=${pos.latitude},${pos.longitude}',
        );
        final whatsappUri = Uri.parse(
          'whatsapp://send?phone=$phone&text=$message',
        );
        if (await canLaunchUrl(whatsappUri)) {
          await launchUrl(whatsappUri);
        } else {
          logger.e('WhatsApp açılamadı: $phone');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ekran boyutunu alarak butonu dinamik boyutlandırmak için
    final double buttonSize = MediaQuery.of(context).size.width * 0.55;

    return ElevatedButton(
      onPressed: _handleTap,
      style: ElevatedButton.styleFrom(
        // SOS butonu için temada tanımladığınız tehlike rengi
        backgroundColor: AppColors.dangerColor,
        shape: const CircleBorder(),
        // Butonun boyutunu ekran genişliğine göre dinamik ayarla
        padding: EdgeInsets.all(buttonSize / 4),
        elevation: 10, // Daha belirgin bir yükseltme
        shadowColor: AppColors.dangerColor.withOpacity(
          0.7,
        ), // Tehlike rengiyle uyumlu gölge
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Sütunun minimum alanını kullan
        children: [
          Icon(
            Icons.sos, // Daha modern bir SOS ikonu
            size: buttonSize / 2,
            color: AppColors.primaryColor, // Metin ve ikon için kontrast rengi
          ),
          const SizedBox(height: 8),
          Text(
            'emergencyButtonText'.tr(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.bold,
              fontSize: buttonSize / 10,
              color:
                  AppColors.primaryColor, // Metin ve ikon için kontrast rengi
            ),
          ),
        ],
      ),
    );
  }
}
