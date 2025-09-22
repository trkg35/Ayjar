import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ayjar2/services/location_service.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:ayjar2/home/emergency_page.dart';
import 'package:ayjar2/home/resources_page.dart';
import 'package:ayjar2/home/settings_page.dart';
import 'package:ayjar2/home/donate_page.dart';
import 'package:ayjar2/home/add_contact_page.dart';
import 'package:logger/logger.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final Logger logger = Logger();
  bool _sosPressedOnce = false;

  List<Map<String, dynamic>> trustedContacts = [];

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
    _screens.addAll([
      const EmergencyPage(),
      const ResourcesPage(),
      ProfileTab(contacts: trustedContacts, onAddContact: _addContact),
      const DonatePage(),
      const SettingsPage(),
    ]);
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getStringList('trusted_contacts') ?? [];
    if (!mounted) return;
    setState(() {
      trustedContacts = contactsJson
          .map((e) => Map<String, dynamic>.from(jsonDecode(e)))
          .toList();
    });
  }

  Future<void> _addContact() async {
    final newContact = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddContactPage()),
    );

    if (!mounted) return;
    if (newContact != null) {
      setState(() {
        trustedContacts.add(Map<String, dynamic>.from(newContact));
      });
    }
  }

  void _handleSOS() async {
    if (!_sosPressedOnce) {
      _sosPressedOnce = true;
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('sosPressAgain'.tr())));
      Future.delayed(const Duration(seconds: 2), () {
        _sosPressedOnce = false;
      });
      return;
    }

    _sosPressedOnce = false;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('sosConfirmTitle'.tr()),
        content: Text('sosConfirmMessage'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('no'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('yes'.tr()),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (confirm == false) {
      final reasonController = TextEditingController();
      final reason = await showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('sosCancelReason'.tr()),
          content: TextField(
            controller: reasonController,
            decoration: InputDecoration(hintText: 'enterReason'.tr()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('cancel'.tr()),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, reasonController.text.trim()),
              child: Text('ok'.tr()),
            ),
          ],
        ),
      );

      if (!mounted) return;
      await _sendSOS(reason: reason);
    }

    if (confirm == true) {
      await _sendSOS();
    }
  }

  Future<void> _sendSOS({String? reason}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final position = await getCurrentLocation();

    final sosData = {
      'userId': user.uid,
      'fullName': user.displayName ?? 'Unknown',
      'email': user.email ?? 'Unknown',
      'timestamp': DateTime.now().toIso8601String(),
      'latitude': position?.latitude ?? 0.0,
      'longitude': position?.longitude ?? 0.0,
      'reason': reason ?? 'No reason provided',
    };

    try {
      final ref = FirebaseDatabase.instance.ref('sos_requests/${user.uid}');
      await ref.set(sosData);

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('sosSent'.tr())));
      logger.i('SOS gönderildi: $sosData');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('sosFailed'.tr())));
      logger.e('SOS gönderilemedi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.accentColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 0) {
            _handleSOS();
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.warning, size: 32),
            label: 'help'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.info),
            label: 'resources'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: 'profile'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite),
            label: 'donate'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: 'settings'.tr(),
          ),
        ],
      ),
    );
  }
}

// Profile tab içine Trusted Contacts listesi ve AddContact butonu
class ProfileTab extends StatelessWidget {
  final List<Map<String, dynamic>> contacts;
  final VoidCallback onAddContact;

  const ProfileTab({
    required this.contacts,
    required this.onAddContact,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Expanded(
            child: contacts.isEmpty
                ? Center(child: Text('noTrustedContacts'.tr()))
                : ListView.builder(
                    itemCount: contacts.length,
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(
                            '${contact['name']} ${contact['surname']}',
                          ),
                          subtitle: Text(contact['phone']),
                          trailing: Text(contact['address'] ?? ''),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onAddContact,
            icon: const Icon(Icons.add),
            label: Text('addContact'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
