import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final Function(String) changeLanguageTo;
  final bool isDark;
  final String Function(String) tr;

  const RegisterScreen({
    super.key,
    required this.toggleTheme,
    required this.changeLanguageTo,
    required this.isDark,
    required this.tr,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool isHidden = true;
  bool isLoading = false;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white60 : const Color(0xFF6E6E73);

  Color get pageBackground =>
      isDarkMode ? const Color(0xFF0B0B0D) : const Color(0xFFF5F6FA);

  Color get pageBackgroundBottom =>
      isDarkMode ? const Color(0xFF151518) : const Color(0xFFE9EDF5);

  String tr(String key) => widget.tr(key);

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneNumberController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final phoneNumber = phoneNumberController.text.trim();
    final password = passwordController.text.trim();

    if (fullName.isEmpty) {
      _showMessage(
        tr("fullNameRequired"),
        isSuccess: false,
      );
      return;
    }

    if (email.isEmpty) {
      _showMessage(
        tr("emailRequired"),
        isSuccess: false,
      );
      return;
    }

    if (!email.contains("@")) {
      _showMessage(
        tr("invalidEmail"),
        isSuccess: false,
      );
      return;
    }

    if (password.length < 6) {
      _showMessage(
        tr("passwordMin"),
        isSuccess: false,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await AuthService.register(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
      );

      if (!mounted) return;

      _showMessage(tr("registerSuccess"));

      await Future.delayed(const Duration(milliseconds: 700));

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      _showMessage(
        e.toString().replaceFirst("Exception: ", ""),
        isSuccess: false,
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showMessage(String message, {bool isSuccess = true}) {
    AppNotification.show(
      context,
      message: message,
      isSuccess: isSuccess,
    );
  }

  BoxDecoration _glassDecoration({double radius = 32}) {
    return BoxDecoration(
      color: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.50),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDarkMode
            ? Colors.white.withOpacity(0.12)
            : Colors.white.withOpacity(0.68),
        width: 0.9,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDarkMode ? 0.26 : 0.055),
          blurRadius: 34,
          spreadRadius: -12,
          offset: const Offset(0, 20),
        ),
      ],
    );
  }

  Widget _glassBox({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double radius = 24,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: padding,
          decoration: _glassDecoration(radius: radius),
          child: child,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFFFF3B30),
        size: 22,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.055)
          : Colors.white.withOpacity(0.46),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      hintStyle: AppFonts.style(
        color: secondaryText,
        fontWeight: FontWeight.w500,
        fontSize: 15.5,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.10)
              : Colors.white.withOpacity(0.66),
          width: 0.9,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(
          color: const Color(0xFFFF3B30).withOpacity(0.70),
          width: 1.1,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildBrandMark() {
    return Column(
      children: [
        _glassBox(
          radius: 28,
          padding: EdgeInsets.zero,
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30).withOpacity(
                isDarkMode ? 0.18 : 0.12,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFFFF3B30).withOpacity(0.20),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF3B30).withOpacity(
                    isDarkMode ? 0.10 : 0.08,
                  ),
                  blurRadius: 18,
                  spreadRadius: -10,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: Color(0xFFFF3B30),
              size: 34,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          tr("registerTitle"),
          textAlign: TextAlign.center,
          style: AppFonts.style(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr("registerSubtitle"),
          textAlign: TextAlign.center,
          style: AppFonts.style(
            fontSize: 15,
            height: 1.35,
            fontWeight: FontWeight.w500,
            color: secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
          decoration: _glassDecoration(radius: 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: fullNameController,
                textInputAction: TextInputAction.next,
                style: AppFonts.style(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15.5,
                ),
                decoration: _inputDecoration(
                  hintText: tr("fullName"),
                  icon: CupertinoIcons.person,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: AppFonts.style(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15.5,
                ),
                decoration: _inputDecoration(
                  hintText: tr("email"),
                  icon: CupertinoIcons.mail,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: phoneNumberController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                style: AppFonts.style(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15.5,
                ),
                decoration: _inputDecoration(
                  hintText: tr("phoneNumberInput"),
                  icon: CupertinoIcons.phone,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: passwordController,
                obscureText: isHidden,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (!isLoading) {
                    _handleRegister();
                  }
                },
                style: AppFonts.style(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15.5,
                ),
                decoration: _inputDecoration(
                  hintText: tr("password"),
                  icon: CupertinoIcons.lock,
                  suffixIcon: IconButton(
                    icon: Icon(
                      isHidden
                          ? CupertinoIcons.eye_slash
                          : CupertinoIcons.eye,
                      color: secondaryText,
                    ),
                    onPressed: () {
                      setState(() {
                        isHidden = !isHidden;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    disabledBackgroundColor:
                        const Color(0xFFFF3B30).withOpacity(0.55),
                    shadowColor: const Color(0xFFFF3B30).withOpacity(0.24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: isLoading
                      ? const CupertinoActivityIndicator(color: Colors.white)
                      : Text(
                          tr("registerBtn"),
                          style: AppFonts.style(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: isLoading ? null : () => Navigator.pop(context),
                behavior: HitTestBehavior.opaque,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      width: double.infinity,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.055)
                            : Colors.white.withOpacity(0.42),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.10)
                              : Colors.white.withOpacity(0.62),
                          width: 0.9,
                        ),
                      ),
                      child: Text(
                        tr("alreadyHaveAccount"),
                        style: AppFonts.style(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFF3B30),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundDecor() {
    return Stack(
      children: [
        Positioned(
          top: -130,
          right: -90,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 54, sigmaY: 54),
            child: Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF3B30).withOpacity(
                      isDarkMode ? 0.20 : 0.13,
                    ),
                    const Color(0xFFFF8A80).withOpacity(
                      isDarkMode ? 0.08 : 0.07,
                    ),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -150,
          left: -105,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 58, sigmaY: 58),
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF9500).withOpacity(
                      isDarkMode ? 0.14 : 0.08,
                    ),
                    const Color(0xFFFFD6A5).withOpacity(
                      isDarkMode ? 0.06 : 0.05,
                    ),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 160,
          left: -120,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 64, sigmaY: 64),
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF007AFF).withOpacity(
                  isDarkMode ? 0.045 : 0.045,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [pageBackground, pageBackgroundBottom],
          ),
        ),
        child: Stack(
          children: [
            _buildBackgroundDecor(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [
                        _buildBrandMark(),
                        const SizedBox(height: 28),
                        _buildRegisterCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}