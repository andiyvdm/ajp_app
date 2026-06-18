import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_fonts.dart';

class LiquidGlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final String homeLabel;
  final String ordersLabel;
  final String profileLabel;
  final bool isDark;
  final bool isVisible;

  const LiquidGlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.homeLabel,
    required this.ordersLabel,
    required this.profileLabel,
    required this.isDark,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _LiquidNavItem(icon: Icons.home_rounded, label: homeLabel),
      _LiquidNavItem(icon: Icons.receipt_long_rounded, label: ordersLabel),
      _LiquidNavItem(icon: Icons.person_rounded, label: profileLabel),
    ];

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 560),
      curve: Curves.easeInOutCubicEmphasized,
      left: 20,
      right: 20,

      // Dibuat tetap 20 agar bottom nav tidak hilang saat scroll.
      bottom: 20,

      child: IgnorePointer(
        // Dibuat tetap false agar nav tetap bisa diklik.
        ignoring: false,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,

          // Dibuat tetap 1 agar nav tetap terlihat.
          opacity: 1,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 560),
                curve: Curves.easeInOutCubicEmphasized,

                // Dibuat tetap 1 agar nav tidak mengecil saat scroll.
                scale: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 30,
                      sigmaY: 30,
                    ),
                    child: Container(
                      height: 72,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.035)
                            : Colors.white.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.075)
                              : Colors.white.withOpacity(0.38),
                          width: 0.75,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(
                              isDark ? 0.13 : 0.045,
                            ),
                            blurRadius: 28,
                            spreadRadius: -16,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          AnimatedAlign(
                            duration: const Duration(milliseconds: 760),
                            curve: Curves.easeInOutCubicEmphasized,
                            alignment: _activeAlignment(currentIndex),
                            child: FractionallySizedBox(
                              widthFactor: 1 / 3,
                              heightFactor: 1,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 24,
                                      sigmaY: 24,
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.white.withOpacity(0.075)
                                            : Colors.white.withOpacity(0.34),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: isDark
                                              ? Colors.white.withOpacity(0.11)
                                              : Colors.white.withOpacity(0.54),
                                          width: 0.75,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              isDark ? 0.10 : 0.035,
                                            ),
                                            blurRadius: 18,
                                            spreadRadius: -14,
                                            offset: const Offset(0, 9),
                                          ),
                                          BoxShadow(
                                            color: Colors.white.withOpacity(
                                              isDark ? 0.025 : 0.16,
                                            ),
                                            blurRadius: 14,
                                            spreadRadius: -14,
                                            offset: const Offset(0, -3),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(items.length, (index) {
                              final item = items[index];
                              final isActive = currentIndex == index;

                              final Color activeColor = isDark
                                  ? Colors.white
                                  : const Color(0xFF1D1D1F);

                              final Color inactiveColor = isDark
                                  ? Colors.white.withOpacity(0.58)
                                  : const Color(0xFF6E6E73).withOpacity(0.92);

                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => onTap(index),
                                  behavior: HitTestBehavior.opaque,
                                  child: Center(
                                    child: AnimatedScale(
                                      duration:
                                          const Duration(milliseconds: 360),
                                      curve: Curves.easeInOutCubicEmphasized,
                                      scale: isActive ? 1.025 : 1.0,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 260,
                                            ),
                                            switchInCurve: Curves.easeOutCubic,
                                            switchOutCurve: Curves.easeInCubic,
                                            transitionBuilder:
                                                (child, animation) {
                                              return FadeTransition(
                                                opacity: animation,
                                                child: ScaleTransition(
                                                  scale: Tween<double>(
                                                    begin: 0.94,
                                                    end: 1,
                                                  ).animate(animation),
                                                  child: child,
                                                ),
                                              );
                                            },
                                            child: Icon(
                                              item.icon,
                                              key: ValueKey(
                                                '${item.label}-$isActive',
                                              ),
                                              size: 22,
                                              color: isActive
                                                  ? activeColor
                                                  : inactiveColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          AnimatedDefaultTextStyle(
                                            duration: const Duration(
                                              milliseconds: 260,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            style: AppFonts.style(
                                              fontSize: 11.5,
                                              height: 1,
                                              fontWeight: isActive
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
                                              letterSpacing: -0.08,
                                              color: isActive
                                                  ? activeColor
                                                  : inactiveColor,
                                            ),
                                            child: Text(
                                              item.label,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Alignment _activeAlignment(int index) {
    switch (index) {
      case 0:
        return Alignment.centerLeft;
      case 1:
        return Alignment.center;
      case 2:
        return Alignment.centerRight;
      default:
        return Alignment.centerLeft;
    }
  }
}

class _LiquidNavItem {
  final IconData icon;
  final String label;

  const _LiquidNavItem({
    required this.icon,
    required this.label,
  });
}