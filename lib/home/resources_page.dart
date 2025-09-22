// lib/screens/resources_page.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:logger/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:ayjar2/services/location_service.dart';

class ResourcesPage extends StatelessWidget {
  // 'const' constructor'ı güvenle kullanabiliriz çünkü durum (state) yok
  const ResourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          'resourcesPageTitle'.tr(),
          style: TextStyle(
            color: AppColors.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'resourcesHelplinesTitle'.tr(),
              'resourcesEmergency'.tr(),
              context,
            ),
            const SizedBox(height: 16),
            _buildResourceCard(
              context,
              'resourcesEmergency'.tr(),
              'resourcesEmergencyCall'.tr(),
              Icons.local_hospital,
              () => _sendSOS(context, 'health'),
            ),
            _buildResourceCard(
              context,
              'resourcesPolice'.tr(),
              'resourcesPoliceCall'.tr(),
              Icons.local_police,
              () => _sendSOS(context, 'police'),
            ),
            _buildResourceCard(
              context,
              'resourcesFire'.tr(),
              'resourcesFireCall'.tr(),
              Icons.local_fire_department,
              () => _sendSOS(context, 'fire'),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader(
              'resourcesInformationTitle'.tr(),
              'resourcesLegalRights'.tr(),
              context,
            ),
            const SizedBox(height: 16),
            _buildResourceCard(
              context,
              'resourcesLegalAid'.tr(),
              'resourcesLegalAidAdvice'.tr(),
              Icons.gavel,
              () {},
            ),
            _buildResourceCard(
              context,
              'resourcesEducational'.tr(),
              'resourcesEducationalLearn'.tr(),
              Icons.school,
              () {},
            ),
            _buildResourceCard(
              context,
              'resourcesMediation'.tr(),
              'resourcesMediationResolve'.tr(),
              Icons.group,
              () {},
            ),
            const SizedBox(height: 32),
            _buildSectionHeader(
              'resourcesWomensSupport'.tr(),
              'resourcesWomensSupportConnect'.tr(),
              context,
            ),
            const SizedBox(height: 16),
            _buildResourceCard(
              context,
              'trustedContactsAddTitle'.tr(),
              'trustedContactsAddDescription'.tr(),
              Icons.contact_page,
              () {},
            ),
            _buildResourceCard(
              context,
              'donateTitle'.tr(),
              'donateSubtitle'.tr(),
              Icons.volunteer_activism,
              () => _openDonationInfo(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String subtitle,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textColor.withAlpha((255 * 0.7).round()),
          ),
        ),
      ],
    );
  }

  Widget _buildResourceCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 36, color: AppColors.secondaryColor),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textColor.withAlpha(
                          (255 * 0.6).round(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.dividerColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendSOS(BuildContext context, String type) async {
    final logger = Logger();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final position = await getCurrentLocation();
    final sosData = {
      'userId': user.uid,
      'email': user.email,
      'timestamp': DateTime.now().toIso8601String(),
      'latitude': position?.latitude ?? 0.0,
      'longitude': position?.longitude ?? 0.0,
      'type': type,
    };

    try {
      final ref = FirebaseDatabase.instance.ref('sos_requests').push();
      await ref.set(sosData);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('sosSent'.tr()),
            backgroundColor: AppColors.successColor,
          ),
        );
      }
      logger.i('SOS gönderildi: $sosData');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('sosFailed'.tr()),
            backgroundColor: AppColors.dangerColor,
          ),
        );
      }
      logger.e('SOS gönderilemedi: $e');
    }
  }

  Future<void> _openDonationInfo(BuildContext context) async {
    final logger = Logger();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final ref = FirebaseDatabase.instance.ref('donation_requests').push();
      await ref.set({
        'userId': user.uid,
        'email': user.email,
        'timestamp': DateTime.now().toIso8601String(),
      });

      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.cardColor,
          title: Text(
            'donateTitle'.tr(),
            style: TextStyle(color: AppColors.textColor),
          ),
          content: Text(
            'donateSubtitle'.tr(),
            style: TextStyle(
              color: AppColors.textColor.withAlpha((255 * 0.7).round()),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final String phoneNumber = '+996995181514';
                  final String message = Uri.encodeComponent(
                    'donationMessage'.tr(),
                  );
                  final Uri whatsappUri = Uri.parse(
                    'whatsapp://send?phone=$phoneNumber&text=$message',
                  );
                  if (await canLaunchUrl(whatsappUri)) {
                    await launchUrl(whatsappUri);
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('cannotOpenWhatsApp'.tr())),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('cannotOpenWhatsApp'.tr())),
                    );
                  }
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                'whatsapp'.tr(),
                style: TextStyle(color: AppColors.secondaryColor),
              ),
            ),
            TextButton(
              onPressed: () async {
                try {
                  final Uri emailLaunchUri = Uri(
                    scheme: 'mailto',
                    path: 'ayjar.kg@yandex.com',
                    queryParameters: {
                      'subject': 'donationSubject'.tr(),
                      'body': 'donationBody'.tr(),
                    },
                  );
                  if (await canLaunchUrl(emailLaunchUri)) {
                    await launchUrl(emailLaunchUri);
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('cannotOpenEmail'.tr())),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('cannotOpenEmail'.tr())),
                    );
                  }
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                'email'.tr(),
                style: TextStyle(color: AppColors.secondaryColor),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'close'.tr(),
                style: TextStyle(
                  color: AppColors.textColor.withAlpha((255 * 0.6).round()),
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      logger.e('Donation dialog hatası: $e');
    }
  }
}
