import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_fonts.dart';

class AppNotification {
  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;
  static VoidCallback? _currentDismiss;

  static void show(
    BuildContext context, {
    required String message,
    bool isSuccess = true,
  }) {
    _dismissTimer?.cancel();
    _currentDismiss?.call();
    _currentEntry = null;
    _currentDismiss = null;

    final overlay = Overlay.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final accentColor = isSuccess
        ? const Color(0xFF34C759)
        : const Color(0xFFFF3B30);

    final textColor = isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

    final backgroundGradient = isDarkMode
        ? [
            Colors.white.withOpacity(0.15),
            Colors.white.withOpacity(0.085),
            Colors.white.withOpacity(0.040),
          ]
        : [
            Colors.white.withOpacity(0.96),
            Colors.white.withOpacity(0.80),
            Colors.white.withOpacity(0.62),
          ];

    final borderColor = isDarkMode
        ? Colors.white.withOpacity(0.18)
        : Colors.white.withOpacity(0.84);

    final innerBorderColor = isDarkMode
        ? Colors.white.withOpacity(0.075)
        : Colors.black.withOpacity(0.035);

    final closeIconColor =
        isDarkMode ? Colors.white.withOpacity(0.60) : const Color(0xFF8E8E93);

    final topPosition = mediaQuery.padding.top + 14;

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) {
        return _AppNotificationOverlay(
          topPosition: topPosition,
          message: message,
          isSuccess: isSuccess,
          isDarkMode: isDarkMode,
          accentColor: accentColor,
          textColor: textColor,
          closeIconColor: closeIconColor,
          backgroundGradient: backgroundGradient,
          borderColor: borderColor,
          innerBorderColor: innerBorderColor,
          onReadyToDismiss: (dismiss) {
            _currentDismiss = dismiss;
          },
          onDismissed: () {
            if (_currentEntry == entry) {
              _currentEntry?.remove();
              _currentEntry = null;
              _currentDismiss = null;
            }
          },
        );
      },
    );

    _currentEntry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(const Duration(milliseconds: 2400), () {
      _currentDismiss?.call();
    });
  }

  static void success(
    BuildContext context,
    String message,
  ) {
    show(
      context,
      message: message,
      isSuccess: true,
    );
  }

  static void error(
    BuildContext context,
    String message,
  ) {
    show(
      context,
      message: message,
      isSuccess: false,
    );
  }
}

class _AppNotificationOverlay extends StatefulWidget {
  final double topPosition;
  final String message;
  final bool isSuccess;
  final bool isDarkMode;
  final Color accentColor;
  final Color textColor;
  final Color closeIconColor;
  final List<Color> backgroundGradient;
  final Color borderColor;
  final Color innerBorderColor;
  final ValueChanged<VoidCallback> onReadyToDismiss;
  final VoidCallback onDismissed;

  const _AppNotificationOverlay({
    required this.topPosition,
    required this.message,
    required this.isSuccess,
    required this.isDarkMode,
    required this.accentColor,
    required this.textColor,
    required this.closeIconColor,
    required this.backgroundGradient,
    required this.borderColor,
    required this.innerBorderColor,
    required this.onReadyToDismiss,
    required this.onDismissed,
  });

  @override
  State<_AppNotificationOverlay> createState() =>
      _AppNotificationOverlayState();
}

class _AppNotificationOverlayState extends State<_AppNotificationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _scaleAnimation;

  bool _isClosing = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      reverseDuration: const Duration(milliseconds: 220),
    );

    final curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _opacityAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(curvedAnimation);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.85),
      end: Offset.zero,
    ).animate(curvedAnimation);

    _scaleAnimation = Tween<double>(
      begin: 0.965,
      end: 1.0,
    ).animate(curvedAnimation);

    widget.onReadyToDismiss(_close);

    _controller.forward();
  }

  Future<void> _close() async {
    if (_isClosing) return;

    _isClosing = true;

    await _controller.reverse();

    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildStatusBadge() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.accentColor.withOpacity(
          widget.isDarkMode ? 0.18 : 0.12,
        ),
        border: Border.all(
          color: widget.accentColor.withOpacity(0.22),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.accentColor.withOpacity(0.16),
            blurRadius: 14,
            spreadRadius: -8,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: widget.isSuccess
            ? _PrecisionCheckIcon(color: widget.accentColor)
            : _PrecisionCloseIcon(color: widget.accentColor),
      ),
    );
  }

  Widget _buildCloseButton() {
    return GestureDetector(
      onTap: _close,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isDarkMode
              ? Colors.white.withOpacity(0.07)
              : Colors.black.withOpacity(0.035),
          border: Border.all(
            color: widget.isDarkMode
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.05),
            width: 0.9,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.close_rounded,
            color: widget.closeIconColor,
            size: 19,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: widget.topPosition,
      left: 18,
      right: 18,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              alignment: Alignment.topCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 34,
                    sigmaY: 34,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.backgroundGradient,
                      ),
                      border: Border.all(
                        color: widget.borderColor,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(
                            widget.isDarkMode ? 0.32 : 0.11,
                          ),
                          blurRadius: 34,
                          spreadRadius: -14,
                          offset: const Offset(0, 18),
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(
                            widget.isDarkMode ? 0.045 : 0.48,
                          ),
                          blurRadius: 18,
                          spreadRadius: -12,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: widget.innerBorderColor,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          _buildStatusBadge(),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              widget.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.style(
                                fontSize: 14.4,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.28,
                                height: 1.22,
                                color: widget.textColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _buildCloseButton(),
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
}

class _PrecisionCheckIcon extends StatelessWidget {
  final Color color;

  const _PrecisionCheckIcon({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(
        painter: _PrecisionCheckPainter(color),
      ),
    );
  }
}

class _PrecisionCheckPainter extends CustomPainter {
  final Color color;

  _PrecisionCheckPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.20, size.height * 0.54)
      ..lineTo(size.width * 0.43, size.height * 0.76)
      ..lineTo(size.width * 0.82, size.height * 0.28);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PrecisionCheckPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _PrecisionCloseIcon extends StatelessWidget {
  final Color color;

  const _PrecisionCloseIcon({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 17,
      height: 17,
      child: CustomPaint(
        painter: _PrecisionClosePainter(color),
      ),
    );
  }
}

class _PrecisionClosePainter extends CustomPainter {
  final Color color;

  _PrecisionClosePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.24, size.height * 0.24),
      Offset(size.width * 0.76, size.height * 0.76),
      paint,
    );

    canvas.drawLine(
      Offset(size.width * 0.76, size.height * 0.24),
      Offset(size.width * 0.24, size.height * 0.76),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PrecisionClosePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}