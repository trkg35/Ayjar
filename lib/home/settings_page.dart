// lib/screens/settings_page.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;

  User? _user;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
    _loadUserSettings();
  }

  Future<void> _loadUserSettings() async {
    if (_user == null) return;

    final ref = FirebaseDatabase.instance.ref(
      'users/${_user!.uid}/notificationsEnabled',
    );
    final snapshot = await ref.get();
    if (snapshot.exists && snapshot.value != null) {
      final value = snapshot.value;
      if (value is bool) {
        setState(() {
          _notificationsEnabled = value;
        });
      }
    }
  }

  Future<void> _updateNotificationSetting(bool value) async {
    setState(() {
      _notificationsEnabled = value;
    });
    if (_user == null) return;

    final ref = FirebaseDatabase.instance.ref('users/${_user!.uid}');
    await ref.update({'notificationsEnabled': value});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'bottomNavSettings'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _buildSectionTitle('settingsGeneral'.tr()),
          _buildLanguageTile(),
          const SizedBox(height: 24),
          _buildSectionTitle('settingsNotifications'.tr()),
          _buildNotificationSwitch(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.accentColor,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildLanguageTile() {
    return ListTile(
      title: Text('settingsLanguage'.tr()),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getLanguageName(context.locale.languageCode),
            style: const TextStyle(color: Colors.black),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: () => _showLanguageDialog(context),
    );
  }

  Widget _buildNotificationSwitch() {
    return SwitchListTile(
      title: Text('settingsEnableAlerts'.tr()),
      value: _notificationsEnabled,
      onChanged: _updateNotificationSetting,
      activeThumbColor: AppColors.accentColor,
      activeTrackColor: AppColors.accentColor.withAlpha(100),
      inactiveThumbColor: Colors.grey.shade600,
      inactiveTrackColor: Colors.grey.shade300,
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.primaryColor,
          title: Text(
            'settingsSelectLanguage'.tr(),
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _supportedLanguages
                .map(
                  (lang) => _buildLanguageOption(
                    context,
                    lang['code']!,
                    lang['name']!,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    String langCode,
    String langName,
  ) {
    return ListTile(
      title: Text(langName, style: const TextStyle(color: Colors.black)),
      onTap: () {
        context.setLocale(Locale(langCode));
        Navigator.of(context).pop();
      },
      trailing: context.locale.languageCode == langCode
          ? const Icon(Icons.check, color: AppColors.accentColor)
          : null,
    );
  }

  final List<Map<String, String>> _supportedLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'tr', 'name': 'Türkçe'},
    {'code': 'ky', 'name': 'Кыргызча'},
    {'code': 'ru', 'name': 'Русский'},
  ];

  String _getLanguageName(String langCode) {
    final lang = _supportedLanguages.firstWhere(
      (element) => element['code'] == langCode,
      orElse: () => {'code': 'en', 'name': 'English'},
    );
    return lang['name']!;
  }
}
