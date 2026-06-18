import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../widgets/liquid_glass_bottom_nav.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback toggleTheme;
  final Function(String) changeLanguageTo;
  final String Function(String) tr;

  const MainScreen({
    super.key,
    required this.isDark,
    required this.toggleTheme,
    required this.changeLanguageTo,
    required this.tr,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedBottomIndex = 0;
  int _previousBottomIndex = 0;

  bool _isBottomNavVisible = true;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get backgroundTop =>
      isDarkMode ? const Color(0xFF0B0B0D) : const Color(0xFFF2F3F7);

  Color get backgroundBottom =>
      isDarkMode ? const Color(0xFF151518) : const Color(0xFFE4E8EF);

  void changeLanguageFromProfile(String langCode) {
    widget.changeLanguageTo(langCode);
    setState(() {});
  }

  Widget buildBody() {
    final isMovingForward = _selectedBottomIndex > _previousBottomIndex;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        final slideBegin = Offset(
          isMovingForward ? 0.035 : -0.035,
          0,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.985,
              end: 1.0,
            ).animate(curvedAnimation),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: slideBegin,
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: child,
            ),
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(_selectedBottomIndex),
        child: _buildCurrentPage(),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_selectedBottomIndex) {
      case 0:
        return HomeScreen(
          tr: widget.tr,
        );
      case 1:
        return HistoryScreen(
          tr: widget.tr,
        );
      case 2:
        return ProfileScreen(
          tr: widget.tr,
          toggleTheme: widget.toggleTheme,
          changeLanguageTo: changeLanguageFromProfile,
          rootChangeLanguageTo: widget.changeLanguageTo,
          isDark: widget.isDark,
        );
      default:
        return HomeScreen(
          tr: widget.tr,
        );
    }
  }

  void handleBottomNav(int index) {
    if (_selectedBottomIndex == index) return;

    setState(() {
      _previousBottomIndex = _selectedBottomIndex;
      _selectedBottomIndex = index;
      _isBottomNavVisible = true;
    });
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is UserScrollNotification) {
      final direction = notification.direction;
      final pixels = notification.metrics.pixels;

      if (direction == ScrollDirection.reverse &&
          pixels > 24 &&
          _isBottomNavVisible) {
        setState(() {
          _isBottomNavVisible = false;
        });
      }

      if (direction == ScrollDirection.forward && !_isBottomNavVisible) {
        setState(() {
          _isBottomNavVisible = true;
        });
      }
    }

    if (notification.metrics.pixels <= 8 && !_isBottomNavVisible) {
      setState(() {
        _isBottomNavVisible = true;
      });
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundTop,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundTop, backgroundBottom],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: buildBody(),
              ),
              LiquidGlassBottomNav(
                currentIndex: _selectedBottomIndex,
                onTap: handleBottomNav,
                homeLabel: widget.tr("home"),
                ordersLabel: widget.tr("myOrders"),
                profileLabel: widget.tr("profile"),
                isDark: isDarkMode,
                isVisible: _isBottomNavVisible,
              ),
            ],
          ),
        ),
      ),
    );
  }
}