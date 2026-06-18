import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import 'barcode_scanner_screen.dart';
import 'shipment_screen.dart';
import 'tracking_screen.dart';
import 'shipping_cost_screen.dart';
import 'drop_point_screen.dart';
import 'help_screen.dart';
import 'more_info_screen.dart';

class HomeScreen extends StatefulWidget {
  final String Function(String) tr;

  const HomeScreen({
    super.key,
    required this.tr,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PageController? _bannerController;
  Timer? _bannerTimer;

  final GlobalKey _shippingServicesKey = GlobalKey();

  int _currentBanner = 0;
  int _currentPage = 3000;
  double _currentViewportFraction = 1.0;
  bool _isBannerHovered = false;

  final List<Map<String, dynamic>> banners = const [
    {
      "title_id": "Kirim Paket Lebih Mudah",
      "title_en": "Ship Packages Easier",
      "subtitle_id": "Buat order, simpan barcode, lalu tunjukkan ke CS.",
      "subtitle_en": "Create an order, save the barcode, then show it to CS.",
      "button_id": "Buat Order",
      "button_en": "Create Order",
      "action": "shipment",
      "icon": Icons.local_shipping_rounded,
      "gradient": [
        Color(0xFFFF3B30),
        Color(0xFFFF5A45),
        Color(0xFFFF8A65),
      ],
    },
    {
      "title_id": "Pantau Resi Kapan Saja",
      "title_en": "Track Anytime",
      "subtitle_id": "Lihat status dan posisi paket dari nomor resi.",
      "subtitle_en": "Check package status and position from the receipt.",
      "button_id": "Lacak Resi",
      "button_en": "Track",
      "action": "tracking",
      "icon": Icons.location_searching_rounded,
      "gradient": [
        Color(0xFFFF453A),
        Color(0xFFFF6B4A),
        Color(0xFFFFB06E),
      ],
    },
    {
      "title_id": "Cek Ongkir Sebelum Order",
      "title_en": "Check Fee First",
      "subtitle_id": "Bandingkan layanan, berat, estimasi, dan total biaya.",
      "subtitle_en": "Compare service, weight, estimate, and total fee.",
      "button_id": "Cek Ongkir",
      "button_en": "Check Fee",
      "action": "services",
      "icon": Icons.inventory_2_rounded,
      "gradient": [
        Color(0xFFFF3B30),
        Color(0xFFFF7043),
        Color(0xFFFFC076),
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final width = MediaQuery.of(context).size.width;
    final nextViewportFraction = width >= 700 ? 1.0 : 0.92;

    if (_bannerController == null ||
        _currentViewportFraction != nextViewportFraction) {
      _currentViewportFraction = nextViewportFraction;

      _bannerController?.dispose();
      _bannerController = PageController(
        viewportFraction: _currentViewportFraction,
        initialPage: _currentPage,
      );
    }
  }

  void _startAutoSlide() {
    _bannerTimer?.cancel();

    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final controller = _bannerController;

      if (_isBannerHovered) return;
      if (controller == null || !controller.hasClients) return;

      _currentPage++;

      controller.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController?.dispose();
    super.dispose();
  }

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white60 : const Color(0xFF6E6E73);

  String get currentLanguageCode {
    return widget.tr("home") == "Home" ? "en" : "id";
  }

  String tx(String id, String en) {
    return currentLanguageCode == "en" ? en : id;
  }

  TextStyle get titleLarge => AppFonts.style(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
        color: primaryText,
      );

  TextStyle get sectionTitleStyle => AppFonts.style(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: primaryText,
      );

  TextStyle get bodySmall => AppFonts.style(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.25,
        color: secondaryText,
      );

  void _openShipmentScreen({String? serviceType}) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) {
          return ShipmentScreen(
            tr: widget.tr,
            initialServiceType: serviceType,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return FadeTransition(
            opacity: curvedAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.985,
                  end: 1.0,
                ).animate(curvedAnimation),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  void _openTrackingScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TrackingScreen(tr: widget.tr),
      ),
    );
  }

  Future<void> _openBarcodeScanner() async {
    final scannedCode = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => BarcodeScannerScreen(tr: widget.tr),
      ),
    );

    if (!mounted) return;

    if (scannedCode == null || scannedCode.trim().isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TrackingScreen(
          tr: widget.tr,
          initialReceiptNumber: scannedCode.trim(),
        ),
      ),
    );
  }

  void _showComingSoon(String featureName) {
    AppNotification.error(
      context,
      tx(
        "$featureName belum tersedia",
        "$featureName is not available yet",
      ),
    );
  }

  void _handleBannerAction(String action) {
    switch (action) {
      case "shipment":
        _openShipmentScreen();
        break;
      case "tracking":
        _openTrackingScreen();
        break;
      case "services":
        _scrollToShippingServices();
        break;
    }
  }

  void _scrollToShippingServices() {
    final currentContext = _shippingServicesKey.currentContext;

    if (currentContext == null) return;

    Scrollable.ensureVisible(
      currentContext,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
      alignment: 0.08,
    );
  }

  Widget _hoverScaleButton({
    required Widget child,
    required VoidCallback? onTap,
    double scale = 0.985,
    double hoverScale = 1.018,
    Duration duration = const Duration(milliseconds: 160),
  }) {
    return _HoverScaleButton(
      onTap: onTap,
      scale: scale,
      hoverScale: hoverScale,
      duration: duration,
      child: child,
    );
  }

  Widget glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double radius = 28,
    VoidCallback? onTap,
  }) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.10),
                      Colors.white.withOpacity(0.04),
                      Colors.black.withOpacity(0.10),
                    ]
                  : [
                      Colors.white.withOpacity(0.68),
                      Colors.white.withOpacity(0.38),
                      Colors.white.withOpacity(0.18),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.56),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.14)
                    : Colors.black.withOpacity(0.035),
                blurRadius: 22,
                spreadRadius: -10,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return card;

    return _hoverScaleButton(
      onTap: onTap,
      child: card,
    );
  }

  Widget sectionTitle(String title) {
    return Text(title, style: sectionTitleStyle);
  }

  Widget buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("AJP Access", style: titleLarge),
        const SizedBox(height: 4),
        Text(
          widget.tr("homeSubtitle"),
          style: bodySmall,
        ),
      ],
    );
  }

  Widget buildSearchBar() {
    return glassCard(
      radius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      child: Row(
        children: [
          Expanded(
            child: _hoverScaleButton(
              onTap: _openTrackingScreen,
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: Color(0xFFFF3B30),
                    size: 27,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.tr("trackingSearchHint"),
                      style: AppFonts.style(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          _HoverGlassIconButton(
            onTap: _openBarcodeScanner,
            isDarkMode: isDarkMode,
            iconColor: primaryText,
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBannerCarousel() {
    final controller = _bannerController;

    if (controller == null) {
      return const SizedBox.shrink();
    }

    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 700;
    final bannerHeight = isWide ? 148.0 : 152.0;
    final bannerWidth = width;
    final maxBannerWidth = width;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isBannerHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isBannerHovered = false;
        });
      },
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxBannerWidth,
              ),
              child: SizedBox(
                width: bannerWidth,
                height: bannerHeight,
                child: PageView.builder(
                  controller: controller,
                  clipBehavior: Clip.hardEdge,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                      _currentBanner = index % banners.length;
                    });
                  },
                  itemBuilder: (context, index) {
                    final bannerIndex = index % banners.length;
                    final item = banners[bannerIndex];
                    final colors = item["gradient"] as List<Color>;
                    final action = item["action"] as String;

                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 8 : 6,
                      ),
                      child: _hoverScaleButton(
                        onTap: () => _handleBannerAction(action),
                        hoverScale: 1.0,
                        scale: 0.992,
                        duration: const Duration(milliseconds: 130),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: colors,
                                    stops: const [0.0, 0.52, 1.0],
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withOpacity(0.08),
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.05),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 18,
                                top: 0,
                                bottom: 0,
                                child: Center(
                                  child: Container(
                                    width: isWide ? 62 : 58,
                                    height: isWide ? 62 : 58,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.16),
                                      borderRadius: BorderRadius.circular(21),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.22),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Icon(
                                      item["icon"] as IconData,
                                      size: isWide ? 32 : 30,
                                      color: Colors.white.withOpacity(0.88),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(24, 18, 108, 18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx(
                                        item["title_id"] as String,
                                        item["title_en"] as String,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppFonts.style(
                                        fontSize: isWide ? 23 : 20.5,
                                        height: 1.05,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.56,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: Text(
                                        tx(
                                          item["subtitle_id"] as String,
                                          item["subtitle_en"] as String,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.style(
                                          fontSize: isWide ? 13.5 : 12.8,
                                          height: 1.28,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.08,
                                          color: Colors.white.withOpacity(0.90),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.18),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color:
                                              Colors.white.withOpacity(0.25),
                                          width: 0.8,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            tx(
                                              item["button_id"] as String,
                                              item["button_en"] as String,
                                            ),
                                            style: AppFonts.style(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.10,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 13,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) {
                final active = index == _currentBanner;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFFFF3B30)
                        : Colors.grey.withOpacity(isDarkMode ? 0.38 : 0.28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget menuItem({
    required IconData icon,
    required String title,
    required Color color,
    VoidCallback? onTap,
  }) {
    return _AnimatedMenuItem(
      icon: icon,
      title: title,
      color: color,
      isDarkMode: isDarkMode,
      primaryText: primaryText,
      onTap: onTap,
    );
  }

  Widget _buildResponsiveMenuSection({
    required List<Widget> children,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final sectionHeight = width >= 900
            ? 128.0
            : width >= 600
                ? 122.0
                : 118.0;

        final horizontalPadding = width >= 700 ? 20.0 : 12.0;

        return glassCard(
          radius: 32,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 16,
          ),
          child: SizedBox(
            height: sectionHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(children.length, (index) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: index == 0 ? 0 : 4,
                      right: index == children.length - 1 ? 0 : 4,
                    ),
                    child: children[index],
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Widget buildServiceSection() {
    return _buildResponsiveMenuSection(
      children: [
        menuItem(
          icon: Icons.local_shipping_rounded,
          title: widget.tr("regular"),
          color: const Color(0xFFFF3B30),
          onTap: () => _openShipmentScreen(serviceType: "Regular"),
        ),
        menuItem(
          icon: Icons.flash_on_rounded,
          title: widget.tr("express"),
          color: const Color(0xFFFF9500),
          onTap: () => _openShipmentScreen(serviceType: "Express"),
        ),
        menuItem(
          icon: Icons.savings_outlined,
          title: widget.tr("economy"),
          color: const Color(0xFF34C759),
          onTap: () => _openShipmentScreen(serviceType: "Economy"),
        ),
        menuItem(
          icon: Icons.inventory_rounded,
          title: widget.tr("cargo"),
          color: const Color(0xFF5856D6),
          onTap: () => _openShipmentScreen(serviceType: "Cargo"),
        ),
      ],
    );
  }

  Widget buildFeatureSection() {
    final neutralColor = isDarkMode ? Colors.white70 : const Color(0xFF1D1D1F);

    return _buildResponsiveMenuSection(
      children: [
        menuItem(
          icon: Icons.calculate_outlined,
          title: widget.tr("shippingCost"),
          color: neutralColor,
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 420),
                reverseTransitionDuration: const Duration(milliseconds: 320),
                pageBuilder: (context, animation, secondaryAnimation) {
                  return ShippingCostScreen(tr: widget.tr);
                },
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  final curvedAnimation = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );

                  return FadeTransition(
                    opacity: curvedAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.035),
                        end: Offset.zero,
                      ).animate(curvedAnimation),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.985,
                          end: 1.0,
                        ).animate(curvedAnimation),
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        menuItem(
          icon: Icons.location_on_outlined,
          title: widget.tr("dropPoint"),
          color: neutralColor,
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 420),
                reverseTransitionDuration: const Duration(milliseconds: 320),
                pageBuilder: (context, animation, secondaryAnimation) {
                  return DropPointScreen(tr: widget.tr);
                },
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  final curvedAnimation = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );

                  return FadeTransition(
                    opacity: curvedAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.035),
                        end: Offset.zero,
                      ).animate(curvedAnimation),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.985,
                          end: 1.0,
                        ).animate(curvedAnimation),
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        menuItem(
          icon: Icons.support_agent_outlined,
          title: widget.tr("help"),
          color: neutralColor,
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 420),
                reverseTransitionDuration: const Duration(milliseconds: 320),
                pageBuilder: (context, animation, secondaryAnimation) {
                  return HelpScreen(tr: widget.tr);
                },
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  final curvedAnimation = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );

                  return FadeTransition(
                    opacity: curvedAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.035),
                        end: Offset.zero,
                      ).animate(curvedAnimation),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.985,
                          end: 1.0,
                        ).animate(curvedAnimation),
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        menuItem(
          icon: Icons.info_outline_rounded,
          title: widget.tr("moreInfo"),
          color: neutralColor,
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 420),
                reverseTransitionDuration: const Duration(milliseconds: 320),
                pageBuilder: (context, animation, secondaryAnimation) {
                  return MoreInfoScreen(tr: widget.tr);
                },
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  final curvedAnimation = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );

                  return FadeTransition(
                    opacity: curvedAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.035),
                        end: Offset.zero,
                      ).animate(curvedAnimation),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.985,
                          end: 1.0,
                        ).animate(curvedAnimation),
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget buildHomePage() {
    return SingleChildScrollView(
      key: const PageStorageKey<String>('home-scroll'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeader(),
          const SizedBox(height: 22),
          buildSearchBar(),
          const SizedBox(height: 22),
          buildBannerCarousel(),
          const SizedBox(height: 28),
          KeyedSubtree(
            key: _shippingServicesKey,
            child: sectionTitle(widget.tr("shippingServices")),
          ),
          const SizedBox(height: 14),
          buildServiceSection(),
          const SizedBox(height: 28),
          sectionTitle(widget.tr("otherFeatures")),
          const SizedBox(height: 14),
          buildFeatureSection(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return buildHomePage();
  }
}

class _HoverScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final double hoverScale;
  final Duration duration;

  const _HoverScaleButton({
    required this.child,
    required this.onTap,
    required this.scale,
    required this.hoverScale,
    required this.duration,
  });

  @override
  State<_HoverScaleButton> createState() => _HoverScaleButtonState();
}

class _HoverScaleButtonState extends State<_HoverScaleButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final activeScale = _isPressed
        ? widget.scale
        : _isHovered
            ? widget.hoverScale
            : 1.0;

    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (widget.onTap == null) return;
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.onTap == null) return;
        setState(() {
          _isHovered = false;
          _isPressed = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: activeScale,
          duration: widget.duration,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _isPressed ? 0.86 : 1,
            duration: widget.duration,
            curve: Curves.easeOutCubic,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _HoverGlassIconButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool isDarkMode;
  final Color iconColor;

  const _HoverGlassIconButton({
    required this.child,
    required this.onTap,
    required this.isDarkMode,
    required this.iconColor,
  });

  @override
  State<_HoverGlassIconButton> createState() => _HoverGlassIconButtonState();
}

class _HoverGlassIconButtonState extends State<_HoverGlassIconButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed
        ? 0.94
        : _isHovered
            ? 1.08
            : 1.0;

    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (widget.onTap == null) return;
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.onTap == null) return;
        setState(() {
          _isHovered = false;
          _isPressed = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _isHovered
                  ? const Color(0xFFFF3B30).withOpacity(
                      widget.isDarkMode ? 0.22 : 0.12,
                    )
                  : widget.isDarkMode
                      ? Colors.white.withOpacity(0.10)
                      : Colors.white.withOpacity(0.72),
              borderRadius: BorderRadius.circular(_isHovered ? 17 : 15),
              border: Border.all(
                color: _isHovered
                    ? const Color(0xFFFF3B30).withOpacity(0.34)
                    : Colors.white.withOpacity(
                        widget.isDarkMode ? 0.10 : 0.72,
                      ),
                width: 0.9,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF3B30).withOpacity(0.20),
                        blurRadius: 18,
                        spreadRadius: -6,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: IconTheme(
              data: IconThemeData(
                color: _isHovered
                    ? const Color(0xFFFF3B30)
                    : widget.iconColor,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedMenuItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final Color color;
  final bool isDarkMode;
  final Color primaryText;
  final VoidCallback? onTap;

  const _AnimatedMenuItem({
    required this.icon,
    required this.title,
    required this.color,
    required this.isDarkMode,
    required this.primaryText,
    required this.onTap,
  });

  @override
  State<_AnimatedMenuItem> createState() => _AnimatedMenuItemState();
}

class _AnimatedMenuItemState extends State<_AnimatedMenuItem> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final iconScale = _isPressed
        ? 0.96
        : _isHovered
            ? 1.08
            : 1.0;

    final itemScale = _isPressed ? 0.985 : 1.0;
    final lift = _isHovered ? -5.0 : 0.0;

    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (widget.onTap == null) return;
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.onTap == null) return;
        setState(() {
          _isHovered = false;
          _isPressed = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 90;

            final iconBoxSize = isCompact ? 50.0 : 58.0;
            final iconSize = isCompact ? 24.0 : 27.0;
            final fontSize = isCompact ? 11.5 : 13.0;

            return AnimatedScale(
              scale: itemScale,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSlide(
                    offset: Offset(0, lift / 100),
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: AnimatedScale(
                      scale: iconScale,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        width: iconBoxSize,
                        height: iconBoxSize,
                        decoration: BoxDecoration(
                          color: widget.color.withOpacity(
                            widget.isDarkMode
                                ? (_isHovered ? 0.28 : 0.20)
                                : (_isHovered ? 0.18 : 0.12),
                          ),
                          borderRadius: BorderRadius.circular(
                            _isHovered ? 23 : 20,
                          ),
                          border: Border.all(
                            color: _isHovered
                                ? widget.color.withOpacity(0.34)
                                : Colors.transparent,
                            width: 0.9,
                          ),
                          boxShadow: _isHovered
                              ? [
                                  BoxShadow(
                                    color: widget.color.withOpacity(
                                      widget.isDarkMode ? 0.20 : 0.16,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: -8,
                                    offset: const Offset(0, 10),
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          widget.icon,
                          size: iconSize,
                          color: widget.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOutCubic,
                    style: AppFonts.style(
                      fontSize: fontSize,
                      height: 1.12,
                      fontWeight:
                          _isHovered ? FontWeight.w900 : FontWeight.w700,
                      color: widget.primaryText,
                    ),
                    child: SizedBox(
                      height: 32,
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
