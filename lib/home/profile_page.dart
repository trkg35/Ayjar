// lib/screens/profile_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ayjar2/home/add_contact_page.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:logger/logger.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Logger _logger = Logger();
  User? _currentUser;
  Map<String, dynamic>? _userData;
  List<Map<String, dynamic>> _trustedContacts = [];
  List<Map<String, dynamic>> _sosHistory = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadTrustedContactsFromPrefs();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'profileNotLoggedIn'.tr();
          });
        }
        return;
      }

      final userRef = FirebaseDatabase.instance.ref('users/${user.uid}');
      final userSnapshot = await userRef.get();

      final sosRef = FirebaseDatabase.instance.ref('sos_requests');
      final sosSnapshot = await sosRef
          .orderByChild('userId')
          .equalTo(user.uid)
          .get();

      if (!mounted) return;

      setState(() {
        _currentUser = user;
        if (userSnapshot.value != null) {
          _userData = Map<String, dynamic>.from(userSnapshot.value as Map);
        } else {
          _userData = {};
          _error = 'profileDataNotFound'.tr();
        }

        _sosHistory = [];
        if (sosSnapshot.value != null) {
          final Map<String, dynamic> map = Map<String, dynamic>.from(
            sosSnapshot.value as Map,
          );
          _sosHistory.addAll(
            map.values.map((v) => Map<String, dynamic>.from(v)),
          );
          _sosHistory.sort((a, b) {
            final aTime =
                DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime.now();
            final bTime =
                DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime.now();
            return bTime.compareTo(aTime);
          });
        }
        _loading = false;
      });
    } catch (e) {
      _logger.e('Profil verisi yükleme hatası: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'profileLoadingError'.tr();
      });
    }
  }

  Future<void> _loadTrustedContactsFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getStringList('trusted_contacts') ?? [];
    setState(() {
      _trustedContacts = contactsJson
          .map((e) => Map<String, dynamic>.from(jsonDecode(e)))
          .toList();
    });
  }

  Future<void> _saveTrustedContactsToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = _trustedContacts.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('trusted_contacts', contactsJson);
  }

  Future<void> _addContact() async {
    final newContact = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddContactPage()),
    );
    if (newContact != null) {
      setState(() {
        _trustedContacts.add(newContact);
      });
      await _saveTrustedContactsToPrefs();
    }
  }

  Future<void> _editOrDeleteContact(int index) async {
    final contact = _trustedContacts[index];
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(contact['name'] ?? ''),
        content: Text('editOrDeleteContact'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'edit'),
            child: Text('edit'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'delete'),
            child: Text('delete'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
        ],
      ),
    );

    if (result == 'delete') {
      setState(() {
        _trustedContacts.removeAt(index);
      });
      await _saveTrustedContactsToPrefs();
    } else if (result == 'edit') {
      final editedContact = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (_) => AddContactPage(key: ValueKey(contact['phone'])),
        ),
      );
      if (editedContact != null) {
        setState(() {
          _trustedContacts[index] = editedContact;
        });
        await _saveTrustedContactsToPrefs();
      }
    }
  }

  void _editProfile() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('profileEditNotImplemented'.tr())));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null)
      return Center(
        child: Text(
          _error!,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: AppColors.dangerColor),
        ),
      );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'profilePageTitle'.tr(),
          style: TextStyle(
            color: AppColors.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.accentColor),
            onPressed: _editProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 32),
            _buildInfoCard('personalInfoTitle'.tr(), [
              _buildInfoRow('phone'.tr(), _userData!['phone'] ?? 'Yok'),
              _buildInfoRow('idNumber'.tr(), _userData!['idNumber'] ?? 'Yok'),
              _buildInfoRow('address'.tr(), _userData!['address'] ?? 'Yok'),
            ]),
            const SizedBox(height: 24),
            _buildInfoCard('trustedContacts'.tr(), [
              ..._trustedContacts.asMap().entries.map((entry) {
                final index = entry.key;
                final contact = entry.value;
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(contact['name'] ?? ''),
                  subtitle: Text(contact['phone'] ?? ''),
                  onTap: () => _editOrDeleteContact(index),
                );
              }),
              TextButton.icon(
                onPressed: _addContact,
                icon: const Icon(Icons.add),
                label: Text('addTrustedContact'.tr()),
              ),
            ]),
            const SizedBox(height: 24),
            _buildInfoCard(
              'sosHistory'.tr(),
              _sosHistory.isEmpty
                  ? [Text('noSosHistory'.tr())]
                  : _sosHistory.map<Widget>((sos) {
                      final date = sos['timestamp'] != null
                          ? DateTime.tryParse(sos['timestamp'])
                          : null;
                      return ListTile(
                        leading: const Icon(Icons.warning),
                        title: Text(
                          date != null
                              ? DateFormat(
                                  'dd.MM.yyyy HH:mm',
                                ).format(date.toLocal())
                              : 'Bilinmiyor',
                        ),
                        subtitle: Text(sos['type'] ?? 'Bilinmiyor'),
                      );
                    }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundImage: _userData?['profilePhotoUrl'] != null
              ? NetworkImage(_userData!['profilePhotoUrl'])
              : null,
          backgroundColor: AppColors.secondaryColor.withOpacity(0.2),
          child: _userData?['profilePhotoUrl'] == null
              ? Icon(Icons.person, size: 60, color: AppColors.primaryColor)
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          '${_userData?['firstName'] ?? ''} ${_userData?['lastName'] ?? ''}',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _currentUser?.email ?? '',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textColor.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor,
              ),
            ),
            const Divider(color: AppColors.dividerColor),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textColor,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textColor.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
