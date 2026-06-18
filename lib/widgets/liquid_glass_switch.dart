import 'dart:ui';
import 'package:flutter/material.dart';

class LiquidGlassSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  const LiquidGlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeInOutCubic,
        width: 62,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: value
              ? isDark
                  ? Colors.white.withOpacity(0.10)
                  : Colors.white.withOpacity(0.38)
              : isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.white.withOpacity(0.20),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.14)
                : Colors.white.withOpacity(0.58),
            width: 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.18 : 0.05),
              blurRadius: 18,
              spreadRadius: -8,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeInOutCubicEmphasized,
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: value
                          ? isDark
                              ? Colors.white.withOpacity(0.20)
                              : Colors.white.withOpacity(0.72)
                          : isDark
                              ? Colors.white.withOpacity(0.12)
                              : Colors.white.withOpacity(0.58),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.18)
                            : Colors.white.withOpacity(0.82),
                        width: 0.9,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.16 : 0.08),
                          blurRadius: 12,
                          spreadRadius: -6,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      value
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      size: 14,
                      color: isDark ? Colors.white : const Color(0xFF1D1D1F),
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