import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import '../services/auth_service.dart';
import 'main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final Function(String) changeLanguageTo;
  final bool isDark;
  final String Function(String) tr;

  const LoginScreen({
    super.key,
    required this.toggleTheme,
    required this.changeLanguageTo,
    required this.isDark,
    required this.tr,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isHidden = true;
  bool isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode passwordFocusNode = FocusNode();

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white60 : const Color(0xFF6E6E73);

  Color get pageBackground =>
      isDarkMode ? const Color(0xFF0B0B0D) : const Color(0xFFF2F3F7);

  Color get pageBackgroundBottom =>
      isDarkMode ? const Color(0xFF151518) : const Color(0xFFE4E8EF);

  String tr(String key) => widget.tr(key);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      _showMessage(tr("emailRequired"));
      return;
    }

    if (password.isEmpty) {
      _showMessage(tr("passwordRequired"));
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await AuthService.login(
  email: email,
  password: password,
);

if (!mounted) return;

if (result['success'] != true) {
  _showMessage(result['message']);
  return; // STOP DI SINI
}

// LOGIN SUKSES → BARU MASUK APP
Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => MainScreen(
      isDark: widget.isDark,
      toggleTheme: widget.toggleTheme,
      changeLanguageTo: widget.changeLanguageTo,
      tr: widget.tr,
    ),
  ),
);

    } catch (e) {
      _showMessage(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          isDark: widget.isDark,
          toggleTheme: widget.toggleTheme,
          changeLanguageTo: widget.changeLanguageTo,
          tr: widget.tr,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    AppNotification.error(
      context,
      message,
    );
  }

  BoxDecoration _glassDecoration({double radius = 32}) {
    return BoxDecoration(
      color: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.52),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDarkMode
            ? Colors.white.withOpacity(0.12)
            : Colors.white.withOpacity(0.68),
        width: 0.9,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDarkMode ? 0.26 : 0.08),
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
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.10)
              : Colors.white.withOpacity(0.62),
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
          radius: 30,
          padding: EdgeInsets.zero,
          child: Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30).withOpacity(
                isDarkMode ? 0.18 : 0.14,
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: const Color(0xFFFF3B30).withOpacity(0.20),
                width: 0.9,
              ),
            ),
            child: const Icon(
              Icons.local_shipping_rounded,
              color: Color(0xFFFF3B30),
              size: 42,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          tr("appName"),
          style: AppFonts.style(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tr("loginSubtitle"),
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

  Widget _buildLoginCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: _glassDecoration(radius: 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr("loginTitle"),
                style: AppFonts.style(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr("loginSubtitle"),
                style: AppFonts.style(
                  fontSize: 14.5,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                  color: secondaryText,
                ),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) {
                  FocusScope.of(context).requestFocus(passwordFocusNode);
                },
                style: AppFonts.style(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                ),
                decoration: _inputDecoration(
                  hintText: tr("email"),
                  icon: CupertinoIcons.mail,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: passwordController,
                focusNode: passwordFocusNode,
                obscureText: isHidden,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (!isLoading) {
                    _handleLogin();
                  }
                },
                style: AppFonts.style(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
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
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    disabledBackgroundColor:
                        const Color(0xFFFF3B30).withOpacity(0.55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: isLoading
                      ? const CupertinoActivityIndicator(color: Colors.white)
                      : Text(
                          tr("loginBtn"),
                          style: AppFonts.style(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: isLoading ? null : _goToRegister,
                  child: Text(
                    tr("dontHaveAccount"),
                    style: AppFonts.style(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFFF3B30),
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
          top: -92,
          right: -70,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30).withOpacity(
                  isDarkMode ? 0.22 : 0.13,
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -120,
          left: -86,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 44, sigmaY: 44),
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: const Color(0xFFFF9500).withOpacity(
                  isDarkMode ? 0.16 : 0.10,
                ),
                shape: BoxShape.circle,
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
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [
                        _buildBrandMark(),
                        const SizedBox(height: 34),
                        _buildLoginCard(),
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