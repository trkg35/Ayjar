// lib/services/sos_service.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:ayjar2/services/location_service.dart';
import 'package:logger/logger.dart';

final Logger logger = Logger();

class SosService {
  // SOS çağrısı başlat
  static Future<void> triggerSOS(BuildContext context) async {
    bool confirmed = await _confirmSOS(context);
    if (!confirmed) {
      await _handleCancellation(context);
      return;
    }

    // Konumu al
    final position = await getCurrentLocation();

    // Kullanıcı bilgilerini al
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kullanıcı bilgisi alınamadı.')),
        );
      }
      return;
    }

    // Realtime Database'e SOS kaydı oluştur
    try {
      final ref = FirebaseDatabase.instance.ref('sos_requests/${user.uid}');
      await ref.set({
        'userId': user.uid,
        'email': user.email ?? 'Unknown',
        'timestamp': DateTime.now().toIso8601String(),
        'latitude': position?.latitude ?? 0.0,
        'longitude': position?.longitude ?? 0.0,
        'status': 'pending', // AyjarMerkez tarafında işlenecek
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SOS çağrısı gönderildi!')),
        );
      }
      logger.i('SOS gönderildi: ${user.uid}');
    } catch (e) {
      logger.e('SOS gönderilemedi: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('SOS gönderilemedi.')));
      }
    }
  }

  // Kullanıcıya onay sor
  static Future<bool> _confirmSOS(BuildContext context) async {
    if (!context.mounted) return false;

    bool? result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('SOS Çağrısı'),
        content: const Text('Yardım çağırmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hayır'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Evet'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // İptal durumunu kaydet
  static Future<void> _handleCancellation(BuildContext context) async {
    final reasonController = TextEditingController();
    if (!context.mounted) return;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('SOS İptal Nedeni'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            hintText: 'İptal sebebini girin (opsiyonel)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Kapat'),
          ),
          TextButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                final ref = FirebaseDatabase.instance.ref(
                  'sos_cancellations/${user.uid}',
                );
                await ref.set({
                  'userId': user.uid,
                  'reason': reason.isEmpty ? 'Belirtilmedi' : reason,
                  'timestamp': DateTime.now().toIso8601String(),
                });
                logger.i('SOS iptali kaydedildi: ${user.uid}');
              }
              Navigator.of(context).pop();
            },
            child: const Text('Gönder'),
          ),
        ],
      ),
    );
  }
}
