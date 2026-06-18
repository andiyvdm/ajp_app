import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'core/app_fonts.dart';
import 'core/app_strings.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class AppLocale {
  static const id = Locale('id');
  static const en = Locale('en');
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const String _darkModeKey = "ajp_is_dark_mode";
  static const String _languageKey = "ajp_language_code";

  bool isDarkMode = false;
  Locale _locale = AppLocale.id;

  late Future<void> _appInitFuture;

  @override
  void initState() {
    super.initState();
    _appInitFuture = _initApp();
  }

  Future<void> _initApp() async {
    await AuthService.initSession();
    await _loadAppSettings();
  }

  Future<void> _loadAppSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedDarkMode = prefs.getBool(_darkModeKey) ?? false;
    final savedLanguageCode = prefs.getString(_languageKey) ?? "id";

    isDarkMode = savedDarkMode;
    _locale = Locale(savedLanguageCode);
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      isDarkMode = !isDarkMode;
    });

    await prefs.setBool(_darkModeKey, isDarkMode);
  }

  Future<void> changeLanguageTo(String langCode) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _locale = Locale(langCode);
    });

    await prefs.setString(_languageKey, langCode);
  }

  String tr(String key) {
    return t[_locale.languageCode]?[key] ?? key;
  }

  ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    const primaryColor = Color(0xFFFF3B30);
    const lightBackground = Color(0xFFF5F5F7);
    const darkBackground = Color(0xFF0B0B0D);
    const lightText = Color(0xFF1D1D1F);
    const darkText = Color(0xFFF5F5F7);

    final textColor = isDark ? darkText : lightText;

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      platform: TargetPlatform.iOS,
    );

    final appTextTheme = AppFonts.textTheme(
      baseTheme.textTheme,
      textColor,
    );

    return baseTheme.copyWith(
      scaffoldBackgroundColor: isDark ? darkBackground : lightBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: brightness,
        primary: primaryColor,
        surface: isDark ? const Color(0xFF1C1C1E) : Colors.white,
      ),
      textTheme: appTextTheme.copyWith(
        displayLarge: AppFonts.style(
          color: textColor,
          fontSize: 57,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.3,
        ),
        displayMedium: AppFonts.style(
          color: textColor,
          fontSize: 45,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
        ),
        displaySmall: AppFonts.style(
          color: textColor,
          fontSize: 36,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.9,
        ),
        headlineLarge: AppFonts.style(
          color: textColor,
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineMedium: AppFonts.style(
          color: textColor,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
        ),
        headlineSmall: AppFonts.style(
          color: textColor,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: AppFonts.style(
          color: textColor,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.45,
        ),
        titleMedium: AppFonts.style(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
        ),
        titleSmall: AppFonts.style(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        bodyLarge: AppFonts.style(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.25,
        ),
        bodyMedium: AppFonts.style(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.18,
        ),
        bodySmall: AppFonts.style(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.1,
        ),
        labelLarge: AppFonts.style(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
        ),
        labelMedium: AppFonts.style(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
        labelSmall: AppFonts.style(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.05,
        ),
      ),
      primaryTextTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textColor,
        titleTextStyle: AppFonts.style(
          color: textColor,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF111113) : Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: const Color(0xFF8E8E93),
        selectedLabelStyle: AppFonts.style(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: -0.2,
        ),
        unselectedLabelStyle: AppFonts.style(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          letterSpacing: -0.2,
        ),
        type: BottomNavigationBarType.fixed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1.2,
          ),
        ),
        hintStyle: AppFonts.style(
          color: const Color(0xFF8E8E93),
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: AppFonts.style(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          textStyle: AppFonts.style(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return Colors.white;
          }

          return const Color(0xFF8E8E93);
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return primaryColor;
          }

          return isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA);
        }),
      ),
    );
  }

  Widget _buildStartScreen() {
    if (AuthService.isLoggedIn) {
      return MainScreen(
        isDark: isDarkMode,
        toggleTheme: toggleTheme,
        changeLanguageTo: changeLanguageTo,
        tr: tr,
      );
    }

    return LoginScreen(
      isDark: isDarkMode,
      toggleTheme: toggleTheme,
      changeLanguageTo: changeLanguageTo,
      tr: tr,
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF0B0B0D) : const Color(0xFFF5F5F7),
      body: const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFF3B30),
        ),
      ),
    );
  }

  Widget _buildFontWrapper(BuildContext context, Widget? child) {
    final textColor =
        isDarkMode ? const Color(0xFFF5F5F7) : const Color(0xFF1D1D1F);

    return DefaultTextStyle.merge(
      style: AppFonts.style(
        color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
      ),
      child: child ?? const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _appInitFuture,
      builder: (context, snapshot) {
        final isReady = snapshot.connectionState == ConnectionState.done;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'AJP Access',
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: _buildFontWrapper,
          home: isReady ? _buildStartScreen() : _buildLoadingScreen(),
        );
      },
    );
  }
}