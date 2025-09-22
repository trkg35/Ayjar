import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:ayjar2/widgets/sos_button.dart';
import 'package:ayjar2/widgets/custom_app_bar.dart';

class EmergencyPage extends StatelessWidget {
  const EmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'emergencyPageTitle'.tr(),
        color: AppColors.dangerColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'emergencyPageHeader'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppColors.textColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'emergencyPageDescription'.tr(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              Center(child: SosButton()),
              const SizedBox(height: 48),
              _buildInstructionCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'instructionsTitle'.tr(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _buildInstructionRow(context, Icons.touch_app, 'instruction1'.tr()),
            _buildInstructionRow(
              context,
              Icons.warning_amber,
              'instruction2'.tr(),
            ),
            _buildInstructionRow(context, Icons.call, 'instruction3'.tr()),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionRow(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
