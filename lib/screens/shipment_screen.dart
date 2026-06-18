import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:barcode_widget/barcode_widget.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import '../services/auth_service.dart';
import '../services/lead_time_calculator.dart';

class ShipmentScreen extends StatefulWidget {
  final String Function(String) tr;
  final String? initialServiceType;

  const ShipmentScreen({
    super.key,
    required this.tr,
    this.initialServiceType,
  });

  @override
  State<ShipmentScreen> createState() => _ShipmentScreenState();
}

class _ShipmentScreenState extends State<ShipmentScreen> {
  final TextEditingController senderNameController = TextEditingController();
  final TextEditingController senderPhoneController = TextEditingController();
  final TextEditingController senderAddressController = TextEditingController();

  final TextEditingController receiverNameController = TextEditingController();
  final TextEditingController receiverPhoneController = TextEditingController();
  final TextEditingController receiverAddressController =
      TextEditingController();

  final TextEditingController weightController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  bool isPickup = true;
  bool agreeTerms = false;
  bool isSaving = false;

  String selectedServiceType = 'Regular';

  final Map<String, List<String>> javaAreas = const {
    'Banten': [
      'Kab. Pandeglang',
      'Kab. Lebak',
      'Kab. Tangerang',
      'Kab. Serang',
      'Kota Tangerang',
      'Kota Cilegon',
      'Kota Serang',
      'Kota Tangerang Selatan',
    ],
    'DKI Jakarta': [
      'Kab. Kepulauan Seribu',
      'Kota Jakarta Pusat',
      'Kota Jakarta Utara',
      'Kota Jakarta Barat',
      'Kota Jakarta Selatan',
      'Kota Jakarta Timur',
    ],
    'Jawa Barat': [
      'Kab. Bogor',
      'Kab. Sukabumi',
      'Kab. Cianjur',
      'Kab. Bandung',
      'Kab. Garut',
      'Kab. Tasikmalaya',
      'Kab. Ciamis',
      'Kab. Kuningan',
      'Kab. Cirebon',
      'Kab. Majalengka',
      'Kab. Sumedang',
      'Kab. Indramayu',
      'Kab. Subang',
      'Kab. Purwakarta',
      'Kab. Karawang',
      'Kab. Bekasi',
      'Kab. Bandung Barat',
      'Kab. Pangandaran',
      'Kota Bogor',
      'Kota Sukabumi',
      'Kota Bandung',
      'Kota Cirebon',
      'Kota Bekasi',
      'Kota Depok',
      'Kota Cimahi',
      'Kota Tasikmalaya',
      'Kota Banjar',
    ],
    'Jawa Tengah': [
      'Kab. Cilacap',
      'Kab. Banyumas',
      'Kab. Purbalingga',
      'Kab. Banjarnegara',
      'Kab. Kebumen',
      'Kab. Purworejo',
      'Kab. Wonosobo',
      'Kab. Magelang',
      'Kab. Boyolali',
      'Kab. Klaten',
      'Kab. Sukoharjo',
      'Kab. Wonogiri',
      'Kab. Karanganyar',
      'Kab. Sragen',
      'Kab. Grobogan',
      'Kab. Blora',
      'Kab. Rembang',
      'Kab. Pati',
      'Kab. Kudus',
      'Kab. Jepara',
      'Kab. Demak',
      'Kab. Semarang',
      'Kab. Temanggung',
      'Kab. Kendal',
      'Kab. Batang',
      'Kab. Pekalongan',
      'Kab. Pemalang',
      'Kab. Tegal',
      'Kab. Brebes',
      'Kota Magelang',
      'Kota Surakarta',
      'Kota Salatiga',
      'Kota Semarang',
      'Kota Pekalongan',
      'Kota Tegal',
    ],
    'DI Yogyakarta': [
      'Kab. Kulon Progo',
      'Kab. Bantul',
      'Kab. Gunungkidul',
      'Kab. Sleman',
      'Kota Yogyakarta',
    ],
    'Jawa Timur': [
      'Kab. Pacitan',
      'Kab. Ponorogo',
      'Kab. Trenggalek',
      'Kab. Tulungagung',
      'Kab. Blitar',
      'Kab. Kediri',
      'Kab. Malang',
      'Kab. Lumajang',
      'Kab. Jember',
      'Kab. Banyuwangi',
      'Kab. Bondowoso',
      'Kab. Situbondo',
      'Kab. Probolinggo',
      'Kab. Pasuruan',
      'Kab. Sidoarjo',
      'Kab. Mojokerto',
      'Kab. Jombang',
      'Kab. Nganjuk',
      'Kab. Madiun',
      'Kab. Magetan',
      'Kab. Ngawi',
      'Kab. Bojonegoro',
      'Kab. Tuban',
      'Kab. Lamongan',
      'Kab. Gresik',
      'Kab. Bangkalan',
      'Kab. Sampang',
      'Kab. Pamekasan',
      'Kab. Sumenep',
      'Kota Kediri',
      'Kota Blitar',
      'Kota Malang',
      'Kota Probolinggo',
      'Kota Pasuruan',
      'Kota Mojokerto',
      'Kota Madiun',
      'Kota Surabaya',
      'Kota Batu',
    ],
  };

  final Map<String, Map<String, dynamic>> serviceConfig = {
    'Regular': {
      'color': const Color(0xFFFF3B30),
      'icon': Icons.local_shipping_rounded,
      'price': 8000,
      'eta_id': '2 - 4 Hari',
      'eta_en': '2 - 4 Days',
      'minWeight': 1.0,
      'maxWeight': 30.0,
      'desc_id': 'Pengiriman standar untuk kebutuhan harian.',
      'desc_en': 'Standard shipping for everyday needs.',
    },
    'Express': {
      'color': const Color(0xFFFF9500),
      'icon': Icons.flash_on_rounded,
      'price': 18000,
      'eta_id': '1 Hari',
      'eta_en': '1 Day',
      'minWeight': 1.0,
      'maxWeight': 15.0,
      'desc_id': 'Pengiriman prioritas cepat untuk paket penting.',
      'desc_en': 'Priority fast shipping for urgent packages.',
    },
    'Economy': {
      'color': const Color(0xFF34C759),
      'icon': Icons.savings_outlined,
      'price': 5000,
      'eta_id': '4 - 7 Hari',
      'eta_en': '4 - 7 Days',
      'minWeight': 1.0,
      'maxWeight': 20.0,
      'desc_id': 'Pengiriman hemat dengan biaya lebih ekonomis.',
      'desc_en': 'Budget-friendly shipping with lower cost.',
    },
    'Cargo': {
      'color': const Color(0xFF5856D6),
      'icon': Icons.inventory_2_rounded,
      'price': 25000,
      'eta_id': '3 - 10 Hari',
      'eta_en': '3 - 10 Days',
      'minWeight': 10.0,
      'maxWeight': 9999.0,
      'desc_id': 'Pengiriman barang besar dan berat.',
      'desc_en': 'Shipping for large and heavy items.',
    },
  };

  Map<String, dynamic> get currentService => serviceConfig[selectedServiceType]!;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0F1115) : const Color(0xFFF5F5F7);

  Color get cardBaseColor =>
      isDarkMode ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.70);

  Color get cardBorderColor =>
      isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.58);

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white70 : const Color(0xFF6E6E73);

  String get currentLanguageCode {
    return widget.tr('home') == 'Home' ? 'en' : 'id';
  }

  String tt(String id, String en) {
    return currentLanguageCode == 'en' ? en : id;
  }

  String normalizeServiceType(String? value) {
    final raw = (value ?? '').trim().toLowerCase();

    switch (raw) {
      case 'regular':
      case 'reguler':
        return 'Regular';
      case 'express':
        return 'Express';
      case 'economy':
      case 'hemat':
        return 'Economy';
      case 'cargo':
      case 'kargo':
        return 'Cargo';
      default:
        return 'Regular';
    }
  }

  String serviceDisplayName(String key) {
    switch (key) {
      case 'Regular':
        return tt('Reguler', 'Regular');
      case 'Express':
        return tt('Ekspres', 'Express');
      case 'Economy':
        return tt('Ekonomi', 'Economy');
      case 'Cargo':
        return tt('Kargo', 'Cargo');
      default:
        return key;
    }
  }

  double get currentWeight {
    return double.tryParse(weightController.text.trim().replaceAll(',', '.')) ??
        0.0;
  }

  String get weightText {
    if (currentWeight <= 0) {
      return tt('Belum diisi', 'Not filled yet');
    }
    final hasDecimal = currentWeight % 1 != 0;
    return '${currentWeight.toStringAsFixed(hasDecimal ? 1 : 0)} KG';
  }

  int get chargedWeight {
    if (currentWeight <= 0) return 0;
    return currentWeight.ceil();
  }

  int get totalShippingCost {
    final price = currentService['price'] as int;
    return chargedWeight * price;
  }

  String get etaText {
    return currentLanguageCode == 'en'
        ? currentService['eta_en'] as String
        : currentService['eta_id'] as String;
  }

  String get serviceDescription {
    return currentLanguageCode == 'en'
        ? currentService['desc_en'] as String
        : currentService['desc_id'] as String;
  }

  String get routeText {
    final origin = senderAddressController.text.trim();
    final destination = receiverAddressController.text.trim();

    if (origin.isEmpty && destination.isEmpty) {
      return tt('Belum diatur', 'Not set yet');
    }
    if (origin.isEmpty) {
      return '${tt('Menuju', 'To')} $destination';
    }
    if (destination.isEmpty) {
      return '${tt('Dari', 'From')} $origin';
    }
    return '$origin → $destination';
  }

  String get methodText => isPickup ? 'Pickup' : 'Dropoff';

  bool get canOrder {
    return senderNameController.text.trim().isNotEmpty &&
        senderAddressController.text.trim().isNotEmpty &&
        receiverNameController.text.trim().isNotEmpty &&
        receiverAddressController.text.trim().isNotEmpty &&
        currentWeight > 0 &&
        agreeTerms &&
        !isSaving;
  }

  @override
  void initState() {
    super.initState();

    selectedServiceType = normalizeServiceType(widget.initialServiceType);

    senderNameController.addListener(_refresh);
    senderPhoneController.addListener(_refresh);
    senderAddressController.addListener(_refresh);
    receiverNameController.addListener(_refresh);
    receiverPhoneController.addListener(_refresh);
    receiverAddressController.addListener(_refresh);
    weightController.addListener(_refresh);
    notesController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    senderNameController.dispose();
    senderPhoneController.dispose();
    senderAddressController.dispose();
    receiverNameController.dispose();
    receiverPhoneController.dispose();
    receiverAddressController.dispose();
    weightController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String formatRupiah(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = text.length - 1; i >= 0; i--) {
      buffer.write(text[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }

  int estimatedDays(String serviceKey) {
    switch (serviceKey) {
      case 'Express':
        return 1;
      case 'Economy':
        return 6;
      case 'Cargo':
        return 8;
      default:
        return 3;
    }
  }

  int calculatedLeadTimeDays() {
    final originCity = senderAddressController.text.trim();
    final destinationCity = receiverAddressController.text.trim();
    final originProvince = _provinceForCity(originCity);
    final destinationProvince = _provinceForCity(destinationCity);

    if (originCity.isEmpty ||
        destinationCity.isEmpty ||
        originProvince == null ||
        destinationProvince == null) {
      return estimatedDays(selectedServiceType);
    }

    return LeadTimeCalculator.calculateByCity(
      originCity: originCity,
      destinationCity: destinationCity,
      originProvince: originProvince,
      destinationProvince: destinationProvince,
      serviceType: selectedServiceType,
    );
  }

  String estimatedDeliveryDateText() {
    final date = DateTime.now().add(Duration(days: calculatedLeadTimeDays()));

    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showMessage(
    String message, {
    bool isSuccess = true,
  }) {
    AppNotification.show(
      context,
      message: message,
      isSuccess: isSuccess,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    IconData? icon,
    String? hintText,
    bool readOnly = false,
  }) {
    final color = currentService['color'] as Color;

    return InputDecoration(
      labelText: null,
      hintText: hintText ?? label,
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              size: 20,
              color: secondaryText.withOpacity(readOnly ? 0.55 : 0.82),
            ),
      hintStyle: AppFonts.style(
        color: secondaryText.withOpacity(0.68),
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.16,
      ),
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(readOnly ? 0.045 : 0.068)
          : Colors.white.withOpacity(readOnly ? 0.56 : 0.76),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(19),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(19),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.060)
              : Colors.white.withOpacity(0.86),
          width: 0.85,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(19),
        borderSide: BorderSide(
          color: color.withOpacity(isDarkMode ? 0.42 : 0.34),
          width: 1.05,
        ),
      ),
    );
  }

  Widget _hoverScaleButton({
    required Widget child,
    required VoidCallback? onTap,
    double scale = 0.985,
    double hoverScale = 1.012,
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

  Widget _buildGlassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    double radius = 28,
    VoidCallback? onTap,
  }) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.105),
                      Colors.white.withOpacity(0.050),
                      Colors.black.withOpacity(0.075),
                    ]
                  : [
                      Colors.white.withOpacity(0.90),
                      Colors.white.withOpacity(0.68),
                      Colors.white.withOpacity(0.46),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.11)
                  : Colors.white.withOpacity(0.90),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.20)
                    : Colors.black.withOpacity(0.045),
                blurRadius: 26,
                spreadRadius: -13,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -34,
                right: -28,
                child: IgnorePointer(
                  child: Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(
                        isDarkMode ? 0.045 : 0.30,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: padding,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );

    if (onTap == null) return card;

    return _hoverScaleButton(
      onTap: onTap,
      hoverScale: 1.006,
      child: card,
    );
  }

  Widget _chip({
    required IconData icon,
    required String label,
  }) {
    final accent = currentService['color'] as Color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.07)
            : Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.85),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppFonts.style(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceHeroCard() {
    final color = currentService['color'] as Color;
    final minWeight = currentService['minWeight'] as double;
    final maxWeight = currentService['maxWeight'] as double;

    return _buildGlassCard(
      radius: 30,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(isDarkMode ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  currentService['icon'] as IconData,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceDisplayName(selectedServiceType),
                      style: AppFonts.style(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tt(
                        'Pengiriman untuk 1 penerima',
                        'Shipping for 1 recipient',
                      ),
                      style: AppFonts.style(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            serviceDescription,
            style: AppFonts.style(
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _chip(
                icon: Icons.payments_outlined,
                label: '${formatRupiah(currentService['price'] as int)} / KG',
              ),
              _chip(icon: Icons.schedule_rounded, label: etaText),
              _chip(
                icon: Icons.keyboard_double_arrow_down_rounded,
                label: '${tt('Min', 'Min')} ${minWeight.toInt()} KG',
              ),
              _chip(
                icon: Icons.keyboard_double_arrow_up_rounded,
                label: maxWeight >= 9999
                    ? tt('Tanpa batas', 'No limit')
                    : '${tt('Max', 'Max')} ${maxWeight.toInt()} KG',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSenderRecipientCard() {
    return _buildGlassCard(
      radius: 30,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          _buildPartyTile(
            accentColor: const Color(0xFF32ADE6),
            title: senderNameController.text.trim().isEmpty
                ? tt('Pengirim', 'Sender')
                : senderNameController.text.trim(),
            subtitle: senderAddressController.text.trim().isEmpty
                ? tt('Masukkan informasi pengirim', 'Enter sender information')
                : senderAddressController.text.trim(),
            trailingText: senderPhoneController.text.trim(),
            onTap: _openSenderSheet,
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            height: 1,
            color: isDarkMode
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.06),
          ),
          _buildPartyTile(
            accentColor: const Color(0xFFFF3B30),
            title: receiverNameController.text.trim().isEmpty
                ? tt('Penerima', 'Recipient')
                : receiverNameController.text.trim(),
            subtitle: receiverAddressController.text.trim().isEmpty
                ? tt('Masukkan informasi penerima', 'Enter recipient information')
                : receiverAddressController.text.trim(),
            trailingText: receiverPhoneController.text.trim(),
            onTap: _openReceiverSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildPartyTile({
    required Color accentColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String trailingText = '',
  }) {
    return _hoverScaleButton(
      onTap: onTap,
      hoverScale: 1.006,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.location_on_rounded,
                color: accentColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.style(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: primaryText,
                          ),
                        ),
                      ),
                      if (trailingText.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            trailingText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.style(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.style(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.contact_page_outlined,
              color: primaryText,
              size: 25,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupDropoffCard() {
    return _buildGlassCard(
      radius: 30,
      padding: const EdgeInsets.all(12),
      child: _buildLiquidSegment(),
    );
  }

  Widget _buildLiquidSegment() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          height: 60,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.11),
                      Colors.white.withOpacity(0.05),
                      Colors.black.withOpacity(0.10),
                    ]
                  : [
                      Colors.white.withOpacity(0.88),
                      Colors.white.withOpacity(0.58),
                      Colors.white.withOpacity(0.30),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.82),
              width: 0.95,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.14)
                    : Colors.black.withOpacity(0.035),
                blurRadius: 22,
                spreadRadius: -12,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeInOutCubic,
                alignment:
                    isPickup ? Alignment.centerLeft : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1,
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDarkMode
                            ? [
                                Colors.white.withOpacity(0.18),
                                Colors.white.withOpacity(0.09),
                              ]
                            : [
                                Colors.white.withOpacity(0.98),
                                Colors.white.withOpacity(0.78),
                              ],
                      ),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.14)
                            : Colors.white.withOpacity(0.88),
                        width: 0.85,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDarkMode
                              ? Colors.black.withOpacity(0.10)
                              : Colors.black.withOpacity(0.025),
                          blurRadius: 14,
                          spreadRadius: -8,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildSegmentLabel(
                      title: 'Pickup',
                      selected: isPickup,
                      onTap: () => setState(() => isPickup = true),
                    ),
                  ),
                  Expanded(
                    child: _buildSegmentLabel(
                      title: 'Dropoff',
                      selected: !isPickup,
                      onTap: () => setState(() => isPickup = false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentLabel({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return _hoverScaleButton(
      onTap: onTap,
      scale: 0.988,
      hoverScale: 1.004,
      duration: const Duration(milliseconds: 140),
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          style: AppFonts.style(
            fontSize: 17,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
            letterSpacing: -0.2,
            color: selected ? primaryText : secondaryText.withOpacity(0.82),
          ),
          child: Text(title),
        ),
      ),
    );
  }

  Widget _buildPackageInputCard() {
    return _buildGlassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tt('Informasi Paket', 'Package Information'),
            style: AppFonts.style(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.35,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            cursorColor: currentService['color'] as Color,
            style: AppFonts.style(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.18,
              color: primaryText,
            ),
            decoration: _inputDecoration(
              label: tt('Berat (KG)', 'Weight (KG)'),
              icon: Icons.scale_outlined,
              hintText: tt('Masukkan berat paket', 'Enter package weight'),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: notesController,
            maxLines: 2,
            cursorColor: currentService['color'] as Color,
            style: AppFonts.style(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.16,
              color: primaryText,
            ),
            decoration: _inputDecoration(
              label: tt('Catatan', 'Notes'),
              icon: Icons.notes_outlined,
              hintText: tt('Tambahkan catatan jika perlu', 'Add notes if needed'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageDetailCard() {
    final notes = notesController.text.trim();

    return _buildGlassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tt('Detail Pengiriman', 'Shipment Details'),
            style: AppFonts.style(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.35,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.055)
                  : const Color(0xFFF7F7FA),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.025),
                width: 0.8,
              ),
            ),
            child: Column(
              children: [
                _compactDetailRow(tt('Rute', 'Route'), routeText),
                _detailDivider(),
                _compactDetailRow(
                  tt('Layanan', 'Service'),
                  serviceDisplayName(selectedServiceType),
                ),
                _detailDivider(),
                _compactDetailRow(tt('Berat', 'Weight'), weightText),
                _detailDivider(),
                _compactDetailRow(tt('Estimasi', 'Estimate'), etaText),
                _detailDivider(),
                _compactDetailRow(tt('Metode', 'Method'), methodText),
                _detailDivider(),
                _compactDetailRow(
                  tt('Catatan', 'Notes'),
                  notes.isEmpty ? tt('Tidak ada', 'None') : notes,
                  multiLine: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactDetailRow(String title, String value, {bool multiLine = false}) {
    return Row(
      crossAxisAlignment:
          multiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 94,
          child: Text(
            title,
            style: AppFonts.style(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: secondaryText,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: multiLine ? null : 2,
            overflow: multiLine ? TextOverflow.visible : TextOverflow.ellipsis,
            style: AppFonts.style(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              height: 1.3,
              color: primaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      height: 1,
      color: isDarkMode
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.04),
    );
  }

  String? _provinceForCity(String city) {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) return null;
    for (final entry in javaAreas.entries) {
      if (entry.value.contains(normalizedCity)) {
        return entry.key;
      }
    }
    return null;
  }

  Future<String?> _showLocationPickerDialog({
    required String title,
    required List<String> items,
    required String? selectedValue,
  }) async {
    if (items.isEmpty) return null;

    final selected = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(isDarkMode ? 0.30 : 0.12),
      builder: (dialogContext) {
        return _buildLiquidGlassDialog(
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppFonts.style(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.35,
                            color: primaryText,
                          ),
                        ),
                      ),
                      _hoverScaleButton(
                        onTap: () => Navigator.pop(dialogContext),
                        hoverScale: 1.006,
                        scale: 0.965,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDarkMode
                                ? Colors.white.withOpacity(0.075)
                                : Colors.white.withOpacity(0.72),
                            border: Border.all(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.08)
                                  : Colors.black.withOpacity(0.045),
                            ),
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.07)
                      : Colors.black.withOpacity(0.045),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSelected = item == selectedValue;
                      return _LocationPickerOptionTile(
                        label: item,
                        selected: isSelected,
                        isDarkMode: isDarkMode,
                        primaryText: primaryText,
                        accentColor: currentService['color'] as Color,
                        onTap: () => Navigator.pop(dialogContext, item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return selected;
  }

  Widget _sheetLocationPickerField({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
    IconData icon = Icons.location_city_rounded,
  }) {
    final enabled = onChanged != null;
    final hasValue = value != null && value.trim().isNotEmpty;
    final displayText = hasValue ? value : hint;

    return _hoverScaleButton(
      onTap: enabled
          ? () async {
              final selected = await _showLocationPickerDialog(
                title: label,
                items: items,
                selectedValue: value,
              );
              if (selected != null) {
                onChanged(selected);
              }
            }
          : null,
      hoverScale: 1.004,
      scale: 0.996,
      duration: const Duration(milliseconds: 130),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: enabled
                    ? isDarkMode
                        ? [
                            Colors.white.withOpacity(0.080),
                            Colors.white.withOpacity(0.040),
                          ]
                        : [
                            Colors.white.withOpacity(0.90),
                            Colors.white.withOpacity(0.64),
                          ]
                    : isDarkMode
                        ? [
                            Colors.white.withOpacity(0.045),
                            Colors.white.withOpacity(0.025),
                          ]
                        : [
                            Colors.white.withOpacity(0.58),
                            Colors.white.withOpacity(0.38),
                          ],
              ),
              border: Border.all(
                color: enabled
                    ? isDarkMode
                        ? Colors.white.withOpacity(0.078)
                        : Colors.white.withOpacity(0.88)
                    : isDarkMode
                        ? Colors.white.withOpacity(0.045)
                        : Colors.black.withOpacity(0.035),
                width: 0.85,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDarkMode ? 0.10 : 0.030),
                  blurRadius: 14,
                  spreadRadius: -12,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: enabled ? secondaryText : secondaryText.withOpacity(0.42),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.style(
                      fontSize: 14.5,
                      fontWeight: hasValue ? FontWeight.w900 : FontWeight.w700,
                      color: hasValue
                          ? primaryText
                          : secondaryText.withOpacity(enabled ? 0.72 : 0.46),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: enabled ? secondaryText : secondaryText.withOpacity(0.42),
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSenderSheet() async {
    final nameController = TextEditingController(text: senderNameController.text);
    final phoneController = TextEditingController(text: senderPhoneController.text);
    final addressController = TextEditingController(text: senderAddressController.text);

    String? selectedProvince = _provinceForCity(addressController.text);
    String? selectedCity = selectedProvince == null
        ? null
        : addressController.text.trim().isEmpty
            ? null
            : addressController.text.trim();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _buildBottomSheet(
          title: tt('Pengirim', 'Sender'),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Column(
                children: [
                  _sheetField(
                    controller: nameController,
                    label: tt('Nama Pengirim', 'Sender Name'),
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _sheetField(
                    controller: phoneController,
                    label: tt('No. Telepon', 'Phone Number'),
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _sheetLocationPickerField(
                    label: tt('Provinsi Pengirim', 'Sender Province'),
                    hint: tt('Pilih provinsi', 'Choose province'),
                    value: selectedProvince,
                    items: javaAreas.keys.toList(),
                    icon: Icons.map_outlined,
                    onChanged: (value) {
                      setSheetState(() {
                        selectedProvince = value;
                        selectedCity = null;
                        addressController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _sheetLocationPickerField(
                    label: tt(
                      'Kota / Kabupaten Pengirim',
                      'Sender City / Regency',
                    ),
                    hint: selectedProvince == null
                        ? tt('Pilih provinsi dulu', 'Choose province first')
                        : tt('Pilih kota', 'Choose city'),
                    value: selectedCity,
                    items: selectedProvince == null
                        ? const <String>[]
                        : javaAreas[selectedProvince] ?? const <String>[],
                    icon: Icons.location_city_rounded,
                    onChanged: selectedProvince == null
                        ? null
                        : (value) {
                            setSheetState(() {
                              selectedCity = value;
                              addressController.text = value ?? '';
                            });
                          },
                  ),
                  const SizedBox(height: 18),
                  _sheetButton(
                    label: tt('Simpan Pengirim', 'Save Sender'),
                    onTap: () {
                      senderNameController.text = nameController.text.trim();
                      senderPhoneController.text = phoneController.text.trim();
                      senderAddressController.text = addressController.text.trim();
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openReceiverSheet() async {
    final nameController = TextEditingController(text: receiverNameController.text);
    final phoneController = TextEditingController(text: receiverPhoneController.text);
    final addressController = TextEditingController(text: receiverAddressController.text);

    String? selectedProvince = _provinceForCity(addressController.text);
    String? selectedCity = selectedProvince == null
        ? null
        : addressController.text.trim().isEmpty
            ? null
            : addressController.text.trim();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _buildBottomSheet(
          title: tt('Penerima', 'Recipient'),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Column(
                children: [
                  _sheetField(
                    controller: nameController,
                    label: tt('Nama Penerima', 'Recipient Name'),
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _sheetField(
                    controller: phoneController,
                    label: tt('No. Telepon', 'Phone Number'),
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _sheetLocationPickerField(
                    label: tt('Provinsi Penerima', 'Recipient Province'),
                    hint: tt('Pilih provinsi', 'Choose province'),
                    value: selectedProvince,
                    items: javaAreas.keys.toList(),
                    icon: Icons.map_outlined,
                    onChanged: (value) {
                      setSheetState(() {
                        selectedProvince = value;
                        selectedCity = null;
                        addressController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _sheetLocationPickerField(
                    label: tt(
                      'Kota / Kabupaten Penerima',
                      'Recipient City / Regency',
                    ),
                    hint: selectedProvince == null
                        ? tt('Pilih provinsi dulu', 'Choose province first')
                        : tt('Pilih kota', 'Choose city'),
                    value: selectedCity,
                    items: selectedProvince == null
                        ? const <String>[]
                        : javaAreas[selectedProvince] ?? const <String>[],
                    icon: Icons.location_city_rounded,
                    onChanged: selectedProvince == null
                        ? null
                        : (value) {
                            setSheetState(() {
                              selectedCity = value;
                              addressController.text = value ?? '';
                            });
                          },
                  ),
                  const SizedBox(height: 18),
                  _sheetButton(
                    label: tt('Simpan Penerima', 'Save Recipient'),
                    onTap: () {
                      receiverNameController.text = nameController.text.trim();
                      receiverPhoneController.text = phoneController.text.trim();
                      receiverAddressController.text = addressController.text.trim();
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBottomSheet({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF181A20) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppFonts.style(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 18),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      cursorColor: currentService['color'] as Color,
      style: AppFonts.style(
        color: primaryText,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.18,
      ),
      decoration: _inputDecoration(label: label, icon: icon),
    );
  }

  Widget _sheetButton({
    required String label,
    required VoidCallback onTap,
  }) {
    final color = currentService['color'] as Color;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: AppFonts.style(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildLiquidGlassDialog({
    required Widget child,
    double radius = 30,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            width: double.infinity,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDarkMode
                    ? [
                        Colors.white.withOpacity(0.12),
                        Colors.white.withOpacity(0.055),
                        Colors.black.withOpacity(0.12),
                      ]
                    : [
                        Colors.white.withOpacity(0.92),
                        Colors.white.withOpacity(0.76),
                        Colors.white.withOpacity(0.58),
                      ],
              ),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.14)
                    : Colors.white.withOpacity(0.96),
                width: 0.95,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDarkMode ? 0.22 : 0.10),
                  blurRadius: 30,
                  spreadRadius: -12,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Future<bool> _showBarcodePopup({
    required String trackingNumber,
  }) async {
    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _BarcodeCountdownDialog(
          trackingNumber: trackingNumber,
          isDarkMode: isDarkMode,
          primaryText: primaryText,
          secondaryText: secondaryText,
          accentColor: currentService['color'] as Color,
          title: tt('Scan Barcode Order', 'Scan Order Barcode'),
          description: tt(
            'Barcode order sudah dibuat. Barcode ini juga tersimpan di Order Saya selama status masih menunggu.',
            'The order barcode has been created. This barcode is also saved in My Orders while the status is waiting.',
          ),
          activeLabel: tt('Tersimpan di Order Saya', 'Saved in My Orders'),
          secondLabel: '',
          closeLabel: tt('Tutup', 'Close'),
          dialogWrapper: (child) => _buildLiquidGlassDialog(child: child),
        );
      },
    );

    return completed == true;
  }

  String _statusAfterBarcodeScan({
    required String currentStatus,
    required String shipmentMethod,
  }) {
    if (currentStatus == 'Pickup Requested') return 'Picked Up';
    if (currentStatus == 'Dropoff Requested') return 'Dropoff Processed';
    if (shipmentMethod.toLowerCase() == 'pickup') return 'Picked Up';
    return 'Dropoff Processed';
  }

  // ✅ DIUBAH: Ganti HTTP ke Firestore
  Future<void> _markShipmentScanned({
    required String trackingNumber,
  }) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('shipments')
          .where('tracking_number', isEqualTo: trackingNumber)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return;

      final docId = query.docs.first.id;
      final data = query.docs.first.data();
      final nextStatus = _statusAfterBarcodeScan(
        currentStatus: data['status']?.toString() ?? '',
        shipmentMethod: data['shipment_method']?.toString() ?? '',
      );
      final originCity = data['origin_city']?.toString() ?? '-';
      final logDescription = nextStatus == 'Picked Up'
          ? 'Barcode berhasil discan. Paket sudah diterima oleh unit pickup.'
          : 'Barcode berhasil discan. Paket dropoff sudah diproses admin.';

      await FirebaseFirestore.instance
          .collection('shipments')
          .doc(docId)
          .update({
        'status': nextStatus,
        'scanned_at': FieldValue.serverTimestamp(),
        'receipt_issued_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('shipments')
          .doc(docId)
          .collection('tracking_logs')
          .add({
        'status': nextStatus,
        'location': originCity,
        'description': logDescription,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Simulasi scan admin tidak boleh menggagalkan order di sisi user.
    }
  }

  Future<void> _showRatePopup({
    required String trackingNumber,
  }) async {
    int selectedRating = 5;
    final TextEditingController reviewController = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setPopupState) {
            return _buildLiquidGlassDialog(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.10)
                          : Colors.white.withOpacity(0.88),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.08)
                            : Colors.white.withOpacity(0.92),
                      ),
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFC107),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tt('Beri Penilaian', 'Give Rating'),
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.45,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    trackingNumber,
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        onPressed: () {
                          setPopupState(() {
                            selectedRating = star;
                          });
                        },
                        icon: Icon(
                          selectedRating >= star
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFFFC107),
                          size: 31,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reviewController,
                    maxLines: 3,
                    cursorColor: currentService['color'] as Color,
                    style: AppFonts.style(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.15,
                      color: primaryText,
                    ),
                    decoration: _inputDecoration(
                      label: tt('Ulasan', 'Review'),
                      icon: Icons.rate_review_outlined,
                      hintText: tt(
                        'Tulis pengalamanmu...',
                        'Write your experience...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: isDarkMode
                                    ? Colors.white24
                                    : Colors.black12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              tt('Nanti', 'Later'),
                              style: AppFonts.style(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              _showMessage(
                                tt(
                                  'Terima kasih atas penilaianmu',
                                  'Thank you for your rating',
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: currentService['color'] as Color,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              tt('Kirim', 'Submit'),
                              style: AppFonts.style(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    reviewController.dispose();
  }

  // ✅ DIUBAH: Ganti HTTP POST ke Firestore
  Future<void> _saveShipment() async {
    final senderName = senderNameController.text.trim();
    final senderAddress = senderAddressController.text.trim();
    final receiverName = receiverNameController.text.trim();
    final receiverAddress = receiverAddressController.text.trim();
    final weight = currentWeight;
    final generatedTrackingNumber =
        'AJP-${DateTime.now().millisecondsSinceEpoch}';
    final userId = AuthService.currentUserId;

    if (senderName.isEmpty ||
        senderAddress.isEmpty ||
        receiverName.isEmpty ||
        receiverAddress.isEmpty ||
        weight <= 0) {
      _showMessage(
        tt('Data pengiriman belum lengkap', 'Shipment data is incomplete'),
        isSuccess: false,
      );
      return;
    }

    if (userId == null) {
      _showMessage(
        tt('User belum login', 'User is not logged in'),
        isSuccess: false,
      );
      return;
    }

    final minWeight = currentService['minWeight'] as double;
    final maxWeight = currentService['maxWeight'] as double;

    if (weight < minWeight) {
      _showMessage(
        tt(
          'Minimal berat untuk ${serviceDisplayName(selectedServiceType)} adalah ${minWeight.toInt()} KG',
          'Minimum weight for ${serviceDisplayName(selectedServiceType)} is ${minWeight.toInt()} KG',
        ),
        isSuccess: false,
      );
      return;
    }

    if (weight > maxWeight) {
      _showMessage(
        tt(
          'Maksimal berat untuk ${serviceDisplayName(selectedServiceType)} adalah ${maxWeight.toInt()} KG',
          'Maximum weight for ${serviceDisplayName(selectedServiceType)} is ${maxWeight.toInt()} KG',
        ),
        isSuccess: false,
      );
      return;
    }

    if (!agreeTerms) {
      _showMessage(
        tt(
          'Kamu harus menyetujui syarat dan ketentuan',
          'You must agree to the terms and conditions',
        ),
        isSuccess: false,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final status = isPickup ? 'Pickup Requested' : 'Dropoff Requested';
      final notes = notesController.text.trim();
      final originProvince = _provinceForCity(senderAddress) ?? '';
      final destinationProvince = _provinceForCity(receiverAddress) ?? '';
      final leadTimeDays = calculatedLeadTimeDays();
      final estimatedDelivery = estimatedDeliveryDateText();

      // ✅ Simpan ke Firestore
      final docRef = await FirebaseFirestore.instance
          .collection('shipments')
          .add({
        'user_id': userId,
        'tracking_number': generatedTrackingNumber,
        'sender_name': senderName,
        'sender_phone': senderPhoneController.text.trim(),
        'sender_address': senderAddress,
        'receiver_name': receiverName,
        'receiver_phone': receiverPhoneController.text.trim(),
        'receiver_address': receiverAddress,
        'origin_city': senderAddress,
        'destination_city': receiverAddress,
        'origin_province': originProvince,
        'destination_province': destinationProvince,
        'service_type': selectedServiceType,
        'shipment_method': isPickup ? 'pickup' : 'dropoff',
        'package_type': 'Goods',
        'package_description': notes,
        'weight': weight,
        'shipping_cost': totalShippingCost,
        'status': status,
        'lead_time_days': leadTimeDays,
        'estimated_delivery': estimatedDelivery,
        'truck_driver': '',
        'truck_plate': '',
        'truck_location': const GeoPoint(0, 0),
        'truck_distance': '',
        'location_updated_at': null,
        'route_step': 0,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // ✅ Tambah tracking log awal
      await docRef.collection('tracking_logs').add({
        'status': status,
        'location': senderAddress,
        'description': tt('Order berhasil dibuat', 'Order created successfully'),
        'created_at': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      _showMessage(
        tt('Order berhasil dibuat', 'Order created successfully'),
      );

      await _showBarcodePopup(
        trackingNumber: generatedTrackingNumber,
      );

      if (!mounted) return;

      _showMessage(
        tt(
          'Barcode tersimpan di Order Saya. Tunjukkan ke CS saat ingin diproses.',
          'Barcode saved in My Orders. Show it to CS when you want it processed.',
        ),
      );

      receiverNameController.clear();
      receiverPhoneController.clear();
      receiverAddressController.clear();
      weightController.clear();
      notesController.clear();

      setState(() {
        agreeTerms = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      _showMessage('Error: $e', isSuccess: false);
    }
  }

  Widget _buildBottomOrderBar() {
    final color = currentService['color'] as Color;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(
            color: isDarkMode
                ? const Color(0xFF181A20).withOpacity(0.88)
                : Colors.white.withOpacity(0.84),
            border: Border(
              top: BorderSide(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.65),
                width: 0.9,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 18,
                spreadRadius: -8,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            size: 28,
                            color: color,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: RichText(
                                key: ValueKey(totalShippingCost),
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${tt('Total', 'Total')} ',
                                      style: AppFonts.style(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: secondaryText,
                                      ),
                                    ),
                                    TextSpan(
                                      text: totalShippingCost <= 0
                                          ? 'Rp -'
                                          : formatRupiah(totalShippingCost),
                                      style: AppFonts.style(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: primaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 128,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: canOrder ? _saveShipment : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          disabledBackgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                tt('Order', 'Order'),
                                style: AppFonts.style(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      agreeTerms = !agreeTerms;
                    });
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: agreeTerms
                              ? color.withOpacity(0.82)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: agreeTerms ? color : Colors.grey.shade400,
                          ),
                        ),
                        child: agreeTerms
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tt(
                            'Saya menyetujui syarat dan ketentuan pengiriman',
                            'I agree to the shipping terms and conditions',
                          ),
                          style: AppFonts.style(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        automaticallyImplyLeading: false,
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Center(
            child: _hoverScaleButton(
              onTap: () => Navigator.pop(context),
              hoverScale: 1.012,
              scale: 0.975,
              child: Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (currentService['color'] as Color).withOpacity(
                    isDarkMode ? 0.16 : 0.08,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: (currentService['color'] as Color).withOpacity(
                      isDarkMode ? 0.24 : 0.18,
                    ),
                    width: 0.9,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (currentService['color'] as Color).withOpacity(
                        isDarkMode ? 0.10 : 0.08,
                      ),
                      blurRadius: 16,
                      spreadRadius: -8,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: currentService['color'] as Color,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
        titleSpacing: 10,
        title: Text(
          tt('Buat Pengiriman', 'Create Shipment'),
          style: AppFonts.style(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.55,
            color: primaryText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 104),
        child: Column(
          children: [
            _buildServiceHeroCard(),
            const SizedBox(height: 12),
            _buildSenderRecipientCard(),
            const SizedBox(height: 12),
            _buildPickupDropoffCard(),
            const SizedBox(height: 12),
            _buildPackageInputCard(),
            const SizedBox(height: 12),
            _buildPackageDetailCard(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomOrderBar(),
    );
  }
}

class _LocationPickerOptionTile extends StatefulWidget {
  final String label;
  final bool selected;
  final bool isDarkMode;
  final Color primaryText;
  final Color accentColor;
  final VoidCallback onTap;

  const _LocationPickerOptionTile({
    required this.label,
    required this.selected,
    required this.isDarkMode,
    required this.primaryText,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_LocationPickerOptionTile> createState() =>
      _LocationPickerOptionTileState();
}

class _LocationPickerOptionTileState extends State<_LocationPickerOptionTile> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _isHovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _isPressed = false;
      }),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _isPressed ? 0.994 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: active
                  ? widget.accentColor.withOpacity(
                      widget.selected
                          ? widget.isDarkMode ? 0.17 : 0.105
                          : widget.isDarkMode ? 0.075 : 0.050,
                    )
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: active
                    ? widget.accentColor.withOpacity(
                        widget.selected
                            ? widget.isDarkMode ? 0.24 : 0.18
                            : widget.isDarkMode ? 0.16 : 0.10,
                      )
                    : Colors.transparent,
                width: 0.75,
              ),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: widget.accentColor.withOpacity(
                          widget.isDarkMode ? 0.10 : 0.055,
                        ),
                        blurRadius: 14,
                        spreadRadius: -11,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.style(
                      fontSize: 14.5,
                      fontWeight: widget.selected
                          ? FontWeight.w900
                          : FontWeight.w700,
                      color: widget.primaryText,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: widget.selected ? 1 : 0,
                  duration: const Duration(milliseconds: 120),
                  child: Icon(
                    Icons.check_rounded,
                    color: widget.accentColor,
                    size: 19,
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

class _BarcodeCountdownDialog extends StatefulWidget {
  final String trackingNumber;
  final bool isDarkMode;
  final Color primaryText;
  final Color secondaryText;
  final Color accentColor;
  final String title;
  final String description;
  final String activeLabel;
  final String secondLabel;
  final String closeLabel;
  final Widget Function(Widget child) dialogWrapper;

  const _BarcodeCountdownDialog({
    required this.trackingNumber,
    required this.isDarkMode,
    required this.primaryText,
    required this.secondaryText,
    required this.accentColor,
    required this.title,
    required this.description,
    required this.activeLabel,
    required this.secondLabel,
    required this.closeLabel,
    required this.dialogWrapper,
  });

  @override
  State<_BarcodeCountdownDialog> createState() =>
      _BarcodeCountdownDialogState();
}

class _BarcodeCountdownDialogState extends State<_BarcodeCountdownDialog> {
  int secondsLeft = 20;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.dialogWrapper(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: widget.isDarkMode
                  ? Colors.white.withOpacity(0.10)
                  : Colors.white.withOpacity(0.88),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.92),
              ),
            ),
            child: Icon(
              Icons.qr_code_2_rounded,
              size: 31,
              color: widget.primaryText,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: AppFonts.style(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.45,
              color: widget.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.description,
            textAlign: TextAlign.center,
            style: AppFonts.style(
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: widget.secondaryText,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.black.withOpacity(0.04)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  spreadRadius: -10,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                BarcodeWidget(
                  barcode: Barcode.code128(),
                  data: widget.trackingNumber,
                  width: double.infinity,
                  height: 92,
                  drawText: false,
                  color: Colors.black,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 12),
                SelectableText(
                  widget.trackingNumber,
                  textAlign: TextAlign.center,
                  style: AppFonts.style(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.25,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: widget.isDarkMode
                  ? Colors.white.withOpacity(0.08)
                  : Colors.white.withOpacity(0.58),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.88),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.bookmark_added_outlined,
                  color: widget.primaryText,
                  size: 19,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    widget.activeLabel,
                    style: AppFonts.style(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: widget.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                widget.closeLabel,
                style: AppFonts.style(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
            opacity: _isPressed ? 0.88 : 1,
            duration: widget.duration,
            curve: Curves.easeOutCubic,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
