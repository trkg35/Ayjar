import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ayjar2/auth/register_screen.dart';
import 'package:ayjar2/theme/app_colors.dart';
import 'package:logger/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ayjar2/home/main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final Logger logger = Logger();

  bool _loading = false;
  User? _currentUser;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _checkSavedUser();
  }

  /// SharedPreferences üzerinden kullanıcıyı kontrol et
  Future<void> _checkSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUid = prefs.getString('userUID');
    if (savedUid != null) {
      final ref = FirebaseDatabase.instance.ref('users/$savedUid');
      final snapshot = await ref.get();
      if (snapshot.exists) {
        if (!mounted) return;
        setState(() {
          _currentUser = FirebaseAuth.instance.currentUser;
          _userData = Map<String, dynamic>.from(snapshot.value as Map);
        });
      }
    }
  }

  /// Giriş yap ve SharedPreferences’a UID kaydet
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    logger.i('Giriş yapılıyor: $email');

    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;

      // Firebase Realtime Database'den kullanıcı verisi al
      final ref = FirebaseDatabase.instance.ref('users/$uid');
      final snapshot = await ref.get();

      if (!mounted) return;

      if (snapshot.exists) {
        setState(() {
          _currentUser = userCredential.user;
          _userData = Map<String, dynamic>.from(snapshot.value as Map);
        });

        // SharedPreferences’a UID kaydet
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userUID', uid);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('loginSuccess'.tr())));

        // Başarılı giriş sonrası ana ekrana yönlendir
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('userNotFound'.tr())));
      }
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'user-not-found') {
        message = 'userNotFound'.tr();
      } else if (e.code == 'wrong-password') {
        message = 'wrongPassword'.tr();
      } else {
        message = 'loginFailed'.tr();
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
      logger.e('Giriş hatası: ${e.message}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('loginFailed'.tr())));
      }
      logger.e('Beklenmedik hata: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Çıkış yap ve SharedPreferences’tan UID sil
  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userUID');

    setState(() {
      _currentUser = null;
      _userData = null;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Eğer kullanıcı zaten giriş yapmışsa
    if (_currentUser != null && _userData != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _userData!['profilePhotoUrl'] != null
                  ? CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(
                        _userData!['profilePhotoUrl'],
                      ),
                    )
                  : const CircleAvatar(
                      radius: 50,
                      child: Icon(Icons.person, size: 50),
                    ),
              const SizedBox(height: 16),
              Text(
                'Hoşgeldiniz, ${_userData!['fullName']}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _signOut,
                child: Text('logoutButton'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    // Login formu
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'loginTitle'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.secondaryColor,
            fontFamily: 'Poppins',
          ),
        ),
        backgroundColor: AppColors.primaryColor,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                const SizedBox(height: 40),
                Text(
                  'loginWelcome'.tr(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'loginSubtitle'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color.fromARGB(179, 0, 0, 0),
                  ),
                ),
                const SizedBox(height: 48),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'emailLabel'.tr(),
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color.fromARGB(179, 0, 0, 0),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accentColor),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accentColor),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'emailRequired'.tr();
                    }
                    if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                      return 'emailInvalid'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'passwordLabel'.tr(),
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color.fromARGB(179, 0, 0, 0),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accentColor),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accentColor),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'passwordRequired'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _loading ? null : _signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        )
                      : Text(
                          'signInButton'.tr(),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.primaryColor,
                            fontFamily: 'Poppins',
                            fontSize: 18,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },
                  child: Text(
                    'signUpLink'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color.fromARGB(179, 0, 0, 0),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
