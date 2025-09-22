// lib/screens/support_page.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ayjar2/theme/app_colors.dart';

// Placeholder alt sayfalar
class LegalHelpPage extends StatelessWidget {
  const LegalHelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('legalHelpTitle'.tr()),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Center(child: Text('Content coming soon...'.tr())),
    );
  }
}

class TrainingsPage extends StatelessWidget {
  const TrainingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('trainingsTitle'.tr()),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Center(child: Text('Content coming soon...'.tr())),
    );
  }
}

class RightsPage extends StatelessWidget {
  const RightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('rightsTitle'.tr()),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Center(child: Text('Content coming soon...'.tr())),
    );
  }
}

class MediationPage extends StatelessWidget {
  const MediationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('mediationServicesTitle'.tr()),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Center(child: Text('Content coming soon...'.tr())),
    );
  }
}

// Asıl SupportPage
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'supportPageTitle'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'supportPageDescription'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Color.fromARGB(179, 0, 0, 0),
              ),
            ),
            const SizedBox(height: 32),
            _buildSupportOption(
              context,
              icon: Icons.gavel,
              title: 'legalHelpTitle'.tr(),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const LegalHelpPage())),
            ),
            const SizedBox(height: 16),
            _buildSupportOption(
              context,
              icon: Icons.school,
              title: 'trainingsTitle'.tr(),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const TrainingsPage())),
            ),
            const SizedBox(height: 16),
            _buildSupportOption(
              context,
              icon: Icons.info,
              title: 'rightsTitle'.tr(),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const RightsPage())),
            ),
            const SizedBox(height: 16),
            _buildSupportOption(
              context,
              icon: Icons.balance,
              title: 'mediationServicesTitle'.tr(),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const MediationPage())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppColors.secondaryColor.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.accentColor.withOpacity(0.2),
        highlightColor: AppColors.accentColor.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: AppColors.accentColor),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}
