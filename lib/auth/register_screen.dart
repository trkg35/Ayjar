// lib/screens/register_screen.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:logger/logger.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:ayjar2/services/location_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ayjar2/home/main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _passportNumberController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final Logger logger = Logger();

  String _citizenship = 'kyrgyz';
  bool _agreedToTerms = false;
  bool _isLoading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('registerTermsError'.tr())));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final uid = userCredential.user!.uid;

      // Realtime Database kaydı
      final userRef = FirebaseDatabase.instance.ref('users/$uid');
      await userRef.set({
        'fullName': _fullNameController.text.trim(),
        'citizenship': _citizenship,
        'idNumber': _citizenship == 'kyrgyz'
            ? _idNumberController.text.trim()
            : null,
        'passportNumber': _citizenship == 'foreign'
            ? _passportNumberController.text.trim()
            : null,
        'phone': _phoneNumberController.text.trim(),
        'email': _emailController.text.trim(),
        'trustedContacts': [],
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Kullanıcı konumunu logla
      final position = await getCurrentLocation();
      if (position != null) {
        logger.i(
          'Kullanıcının konumu: ${position.latitude}, ${position.longitude}',
        );
      }

      // SharedPreferences kaydı
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userEmail', _emailController.text.trim());
      await prefs.setString('userUID', uid);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('registerSuccess'.tr())));

      // MainScreen'e güvenli geçiş
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'weak-password') {
        message = 'weakPassword'.tr();
      } else if (e.code == 'email-already-in-use') {
        message = 'emailInUse'.tr();
      } else {
        message = 'registerFailed'.tr();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      logger.e('Kayıt hatası: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('registerFailed'.tr())));
      logger.e('Beklenmedik hata: $e');
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _idNumberController.dispose();
    _passportNumberController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('registerTitle'.tr()),
        backgroundColor: AppColors.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'registerCreateAccount'.tr(),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'registerSubtitle'.tr(),
                style: const TextStyle(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _buildCitizenshipSelector(),
              const SizedBox(height: 16),
              _buildTextField(
                _fullNameController,
                'fullNameLabel',
                'fullNameRequired',
              ),
              const SizedBox(height: 16),
              _citizenship == 'kyrgyz'
                  ? _buildTextField(
                      _idNumberController,
                      'idNumberLabel',
                      'idNumberRequired',
                      validator: (val) {
                        if (val == null || val.isEmpty)
                          return 'idNumberRequired'.tr();
                        return null;
                      },
                    )
                  : _buildTextField(
                      _passportNumberController,
                      'passportNumberLabel',
                      'passportNumberRequired',
                      validator: (val) {
                        if (val == null || val.isEmpty)
                          return 'passportNumberRequired'.tr();
                        return null;
                      },
                    ),
              const SizedBox(height: 16),
              _buildTextField(
                _phoneNumberController,
                'phoneNumberLabel',
                'phoneNumberRequired',
                keyboard: TextInputType.phone,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'phoneNumberRequired'.tr();
                  if (!RegExp(r'^\+?\d{9,15}$').hasMatch(val))
                    return 'phoneNumberInvalid'.tr();
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _emailController,
                'emailLabel',
                'emailRequired',
                keyboard: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'emailRequired'.tr();
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(val))
                    return 'emailInvalid'.tr();
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _passwordController,
                'passwordLabel',
                'passwordRequired',
                obscure: true,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'passwordRequired'.tr();
                  if (val.length < 6) return 'weakPassword'.tr();
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _confirmPasswordController,
                'confirmPasswordLabel',
                'passwordMismatch',
                obscure: true,
                validator: (val) {
                  if (val != _passwordController.text)
                    return 'passwordMismatch'.tr();
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _agreedToTerms,
                    onChanged: (val) =>
                        setState(() => _agreedToTerms = val ?? false),
                    activeColor: AppColors.accentColor,
                  ),
                  Flexible(
                    child: Text(
                      'registerTerms'.tr(),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                    : Text(
                        'signUpButton'.tr(),
                        style: const TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 18,
                        ),
                      ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'signInLink'.tr(),
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String labelKey,
    String errorKey, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: labelKey.tr(),
        labelStyle: const TextStyle(color: Colors.black54),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.accentColor),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.accentColor),
        ),
      ),
      style: const TextStyle(color: Colors.black),
      validator:
          validator ??
          (val) => val == null || val.isEmpty ? errorKey.tr() : null,
    );
  }

  Widget _buildCitizenshipSelector() {
    return Column(
      children: [
        RadioListTile<String>(
          title: Text(
            'kyrgyzCitizen'.tr(),
            style: const TextStyle(color: Colors.black),
          ),
          value: 'kyrgyz',
          groupValue: _citizenship,
          onChanged: (val) => setState(() => _citizenship = val ?? 'kyrgyz'),
        ),
        RadioListTile<String>(
          title: Text(
            'foreignCitizen'.tr(),
            style: const TextStyle(color: Colors.black),
          ),
          value: 'foreign',
          groupValue: _citizenship,
          onChanged: (val) => setState(() => _citizenship = val ?? 'foreign'),
        ),
      ],
    );
  }
}
