import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';

class ShippingCostScreen extends StatefulWidget {
  final String Function(String) tr;

  const ShippingCostScreen({
    super.key,
    required this.tr,
  });

  @override
  State<ShippingCostScreen> createState() => _ShippingCostScreenState();
}

class _ShippingCostScreenState extends State<ShippingCostScreen> {
  final TextEditingController weightController =
      TextEditingController(text: '1.0');
  final TextEditingController lengthController = TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  String selectedService = 'Regular';

  String? originProvince;
  String? originCity;
  String? destinationProvince;
  String? destinationCity;

  bool hasChecked = false;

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

  final Map<String, Map<String, dynamic>> services = {
    'Regular': {
      'name_id': 'Reguler',
      'name_en': 'Regular',
      'price': 8000,
      'eta_id': '2 - 4 Hari',
      'eta_en': '2 - 4 Days',
      'minWeight': 1.0,
      'maxWeight': 30.0,
      'color': Color(0xFFFF3B30),
      'icon': Icons.local_shipping_rounded,
    },
    'Express': {
      'name_id': 'Ekspres',
      'name_en': 'Express',
      'price': 18000,
      'eta_id': '1 Hari',
      'eta_en': '1 Day',
      'minWeight': 1.0,
      'maxWeight': 15.0,
      'color': Color(0xFFFF9500),
      'icon': Icons.flash_on_rounded,
    },
    'Economy': {
      'name_id': 'Ekonomi',
      'name_en': 'Economy',
      'price': 5000,
      'eta_id': '4 - 7 Hari',
      'eta_en': '4 - 7 Days',
      'minWeight': 1.0,
      'maxWeight': 20.0,
      'color': Color(0xFF34C759),
      'icon': Icons.savings_outlined,
    },
    'Cargo': {
      'name_id': 'Kargo',
      'name_en': 'Cargo',
      'price': 25000,
      'eta_id': '3 - 10 Hari',
      'eta_en': '3 - 10 Days',
      'minWeight': 10.0,
      'maxWeight': 9999.0,
      'color': Color(0xFF5856D6),
      'icon': Icons.inventory_2_rounded,
    },
  };

  Map<String, dynamic> get currentService => services[selectedService]!;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0F1115) : const Color(0xFFF5F5F7);

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white70 : const Color(0xFF6E6E73);

  Color get accentColor => currentService['color'] as Color;

  List<String> get provinceList => javaAreas.keys.toList();

  List<String> get originCityList =>
      originProvince == null ? [] : javaAreas[originProvince] ?? [];

  List<String> get destinationCityList =>
      destinationProvince == null ? [] : javaAreas[destinationProvince] ?? [];

  String get currentLanguageCode {
    return widget.tr('home') == 'Home' ? 'en' : 'id';
  }

  String tt(String id, String en) {
    return currentLanguageCode == 'en' ? en : id;
  }

  String serviceName(String key) {
    final service = services[key]!;
    return currentLanguageCode == 'en'
        ? service['name_en'] as String
        : service['name_id'] as String;
  }

  String etaText(String key) {
    final service = services[key]!;
    return currentLanguageCode == 'en'
        ? service['eta_en'] as String
        : service['eta_id'] as String;
  }

  double _numberFrom(TextEditingController controller) {
    return double.tryParse(controller.text.trim().replaceAll(',', '.')) ?? 0.0;
  }

  double get actualWeight => _numberFrom(weightController);
  double get lengthCm => _numberFrom(lengthController);
  double get widthCm => _numberFrom(widthController);
  double get heightCm => _numberFrom(heightController);

  double get dimensionalWeight {
    if (lengthCm <= 0 || widthCm <= 0 || heightCm <= 0) return 0.0;
    return (lengthCm * widthCm * heightCm) / 6000;
  }

  double get billableWeight {
    final biggest =
        actualWeight > dimensionalWeight ? actualWeight : dimensionalWeight;

    if (biggest <= 0) return 0.0;
    return biggest.ceilToDouble();
  }

  int get totalCost {
    if (billableWeight <= 0) return 0;
    final price = currentService['price'] as int;
    return billableWeight.toInt() * price;
  }

  bool get isWeightValid {
    if (billableWeight <= 0) return false;

    final minWeight = currentService['minWeight'] as double;
    final maxWeight = currentService['maxWeight'] as double;

    return billableWeight >= minWeight && billableWeight <= maxWeight;
  }

  bool get canCheck {
    return originProvince != null &&
        originCity != null &&
        destinationProvince != null &&
        destinationCity != null &&
        isWeightValid;
  }

  String get routeText {
    final from = originCity ?? '-';
    final to = destinationCity ?? '-';

    return '$from → $to';
  }

  @override
  void initState() {
    super.initState();

    weightController.addListener(_markDirty);
    lengthController.addListener(_markDirty);
    widthController.addListener(_markDirty);
    heightController.addListener(_markDirty);
  }

  void _markDirty() {
    if (!mounted) return;

    setState(() {
      hasChecked = false;
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    lengthController.dispose();
    widthController.dispose();
    heightController.dispose();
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

  String formatKg(double value) {
    if (value <= 0) return '0 KG';

    final hasDecimal = value % 1 != 0;
    return '${value.toStringAsFixed(hasDecimal ? 1 : 0)} KG';
  }

  void _increaseWeight() {
    final current = actualWeight <= 0 ? 0 : actualWeight;
    weightController.text = (current + 1).toStringAsFixed(1);
  }

  void _decreaseWeight() {
    final current = actualWeight <= 1 ? 1 : actualWeight;
    final next = current - 1;

    weightController.text = next <= 1 ? '1.0' : next.toStringAsFixed(1);
  }

  void _resetForm() {
    setState(() {
      originProvince = null;
      originCity = null;
      destinationProvince = null;
      destinationCity = null;
      selectedService = 'Regular';
      hasChecked = false;
    });

    weightController.text = '1.0';
    lengthController.clear();
    widthController.clear();
    heightController.clear();
  }

  void _checkCost() {
    if (!canCheck) {
      final minWeight = currentService['minWeight'] as double;
      final maxWeight = currentService['maxWeight'] as double;

      String message = tt(
        'Lengkapi provinsi, kota, dan berat paket',
        'Please complete province, city, and package weight',
      );

      if (billableWeight > 0 && billableWeight < minWeight) {
        message = tt(
          'Minimal berat ${serviceName(selectedService)} adalah ${minWeight.toInt()} KG',
          'Minimum weight for ${serviceName(selectedService)} is ${minWeight.toInt()} KG',
        );
      }

      if (maxWeight < 9999 && billableWeight > maxWeight) {
        message = tt(
          'Maksimal berat ${serviceName(selectedService)} adalah ${maxWeight.toInt()} KG',
          'Maximum weight for ${serviceName(selectedService)} is ${maxWeight.toInt()} KG',
        );
      }

      AppNotification.error(context, message);
      return;
    }

    setState(() {
      hasChecked = true;
    });
  }

  InputDecoration _inputDecoration({
    String? label,
    required String hint,
    IconData? icon,
    String? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffix,
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              size: 20,
              color: secondaryText,
            ),
      labelStyle: AppFonts.style(
        color: secondaryText,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: AppFonts.style(
        color: accentColor,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
      hintStyle: AppFonts.style(
        color: secondaryText.withOpacity(0.65),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      suffixStyle: AppFonts.style(
        color: secondaryText,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.07)
          : Colors.white.withOpacity(0.82),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: accentColor.withOpacity(0.65),
          width: 1.15,
        ),
      ),
    );
  }

  Widget _glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    double radius = 28,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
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
                      Colors.white.withOpacity(0.10),
                      Colors.white.withOpacity(0.045),
                      Colors.black.withOpacity(0.10),
                    ]
                  : [
                      Colors.white.withOpacity(0.92),
                      Colors.white.withOpacity(0.68),
                      Colors.white.withOpacity(0.42),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.11)
                  : Colors.white.withOpacity(0.88),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.18)
                    : Colors.black.withOpacity(0.045),
                blurRadius: 24,
                spreadRadius: -12,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _HoverMiniButton(
          onTap: () => Navigator.pop(context),
          hoverScale: 1.012,
          pressedScale: 0.975,
          child: Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(isDarkMode ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accentColor.withOpacity(isDarkMode ? 0.24 : 0.18),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(isDarkMode ? 0.10 : 0.08),
                  blurRadius: 16,
                  spreadRadius: -8,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: accentColor,
              size: 26,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            tt('Cek Ongkir', 'Delivery Fee'),
            style: AppFonts.style(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              color: primaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRouteCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tt('Rute Pengiriman', 'Shipping Route'),
            style: AppFonts.style(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.35,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 650;

              if (isCompact) {
                return Column(
                  children: [
                    _locationPickerGroup(
                      title: tt('Asal', 'Origin'),
                      icon: Icons.my_location_rounded,
                      provinceValue: originProvince,
                      cityValue: originCity,
                      cityList: originCityList,
                      onProvinceChanged: (value) {
                        setState(() {
                          originProvince = value;
                          originCity = null;
                          hasChecked = false;
                        });
                      },
                      onCityChanged: (value) {
                        setState(() {
                          originCity = value;
                          hasChecked = false;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    _locationPickerGroup(
                      title: tt('Tujuan', 'Destination'),
                      icon: Icons.location_on_outlined,
                      provinceValue: destinationProvince,
                      cityValue: destinationCity,
                      cityList: destinationCityList,
                      onProvinceChanged: (value) {
                        setState(() {
                          destinationProvince = value;
                          destinationCity = null;
                          hasChecked = false;
                        });
                      },
                      onCityChanged: (value) {
                        setState(() {
                          destinationCity = value;
                          hasChecked = false;
                        });
                      },
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _locationPickerGroup(
                      title: tt('Asal', 'Origin'),
                      icon: Icons.my_location_rounded,
                      provinceValue: originProvince,
                      cityValue: originCity,
                      cityList: originCityList,
                      onProvinceChanged: (value) {
                        setState(() {
                          originProvince = value;
                          originCity = null;
                          hasChecked = false;
                        });
                      },
                      onCityChanged: (value) {
                        setState(() {
                          originCity = value;
                          hasChecked = false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _locationPickerGroup(
                      title: tt('Tujuan', 'Destination'),
                      icon: Icons.location_on_outlined,
                      provinceValue: destinationProvince,
                      cityValue: destinationCity,
                      cityList: destinationCityList,
                      onProvinceChanged: (value) {
                        setState(() {
                          destinationProvince = value;
                          destinationCity = null;
                          hasChecked = false;
                        });
                      },
                      onCityChanged: (value) {
                        setState(() {
                          destinationCity = value;
                          hasChecked = false;
                        });
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _locationPickerGroup({
    required String title,
    required IconData icon,
    required String? provinceValue,
    required String? cityValue,
    required List<String> cityList,
    required ValueChanged<String?> onProvinceChanged,
    required ValueChanged<String?> onCityChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.045)
            : Colors.white.withOpacity(0.54),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.06)
              : Colors.white.withOpacity(0.72),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: accentColor,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                title,
                style: AppFonts.style(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _dropdownField(
            label: tt('Provinsi', 'Province'),
            hint: tt('Pilih provinsi', 'Choose province'),
            value: provinceValue,
            items: provinceList,
            onChanged: onProvinceChanged,
          ),
          const SizedBox(height: 10),
          _dropdownField(
            label: tt('Kota / Kabupaten', 'City / Regency'),
            hint: provinceValue == null
                ? tt('Pilih provinsi dulu', 'Choose province first')
                : tt('Pilih kota', 'Choose city'),
            value: cityValue,
            items: cityList,
            onChanged: provinceValue == null ? null : onCityChanged,
          ),
        ],
      ),
    );
  }

  Future<void> _showLiquidPicker({
    required String title,
    required List<String> items,
    required String? selectedValue,
    required ValueChanged<String?> onSelected,
  }) async {
    final picked = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(isDarkMode ? 0.30 : 0.12),
      builder: (dialogContext) {
        return Dialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDarkMode
                          ? [
                              Colors.white.withOpacity(0.13),
                              Colors.white.withOpacity(0.065),
                              Colors.black.withOpacity(0.12),
                            ]
                          : [
                              Colors.white.withOpacity(0.94),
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
                        color:
                            Colors.black.withOpacity(isDarkMode ? 0.30 : 0.11),
                        blurRadius: 32,
                        spreadRadius: -12,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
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
                            _SoftHoverButton(
                              onTap: () => Navigator.pop(dialogContext),
                              hoverScale: 1.012,
                              pressedScale: 0.96,
                              builder: (hovered, pressed) {
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isDarkMode
                                        ? Colors.white.withOpacity(
                                            hovered ? 0.12 : 0.075,
                                          )
                                        : Colors.white.withOpacity(
                                            hovered ? 0.94 : 0.72,
                                          ),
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
                                );
                              },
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
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 4),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final selected = item == selectedValue;

                            return _SoftHoverButton(
                              onTap: () => Navigator.pop(dialogContext, item),
                              hoverScale: 1.004,
                              pressedScale: 0.992,
                              builder: (hovered, pressed) {
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: hovered
                                        ? isDarkMode
                                            ? Colors.white.withOpacity(0.075)
                                            : Colors.white.withOpacity(0.64)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: hovered
                                          ? isDarkMode
                                              ? Colors.white.withOpacity(0.08)
                                              : Colors.white.withOpacity(0.82)
                                          : Colors.transparent,
                                      width: 0.75,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppFonts.style(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: primaryText,
                                          ),
                                        ),
                                      ),
                                      AnimatedOpacity(
                                        opacity: selected ? 1 : 0,
                                        duration:
                                            const Duration(milliseconds: 120),
                                        child: Icon(
                                          Icons.check_rounded,
                                          color: accentColor,
                                          size: 19,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (picked != null) {
      onSelected(picked);
    }
  }

  Widget _dropdownField({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
  }) {
    final enabled = onChanged != null;
    final displayText = value ?? hint;
    final hasValue = value != null && value.trim().isNotEmpty;

    return _SoftHoverButton(
      onTap: enabled
          ? () {
              _showLiquidPicker(
                title: label,
                items: items,
                selectedValue: value,
                onSelected: onChanged,
              );
            }
          : null,
      hoverScale: 1.004,
      pressedScale: 0.994,
      builder: (hovered, pressed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: enabled
                  ? isDarkMode
                      ? [
                          Colors.white.withOpacity(hovered ? 0.105 : 0.080),
                          Colors.white.withOpacity(hovered ? 0.055 : 0.040),
                        ]
                      : [
                          Colors.white.withOpacity(hovered ? 0.96 : 0.88),
                          Colors.white.withOpacity(hovered ? 0.76 : 0.62),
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
              color: hovered
                  ? accentColor.withOpacity(0.22)
                  : enabled
                      ? isDarkMode
                          ? Colors.white.withOpacity(0.075)
                          : Colors.white.withOpacity(0.88)
                      : isDarkMode
                          ? Colors.white.withOpacity(0.045)
                          : Colors.black.withOpacity(0.035),
              width: 0.85,
            ),
            boxShadow: hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDarkMode ? 0.18 : 0.06),
                      blurRadius: 18,
                      spreadRadius: -12,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDarkMode ? 0.09 : 0.025),
                      blurRadius: 14,
                      spreadRadius: -12,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      displayText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.style(
                        fontSize: 14.5,
                        fontWeight:
                            hasValue ? FontWeight.w900 : FontWeight.w700,
                        color: hasValue
                            ? primaryText
                            : secondaryText.withOpacity(enabled ? 0.72 : 0.46),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: pressed ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color:
                          enabled ? secondaryText : secondaryText.withOpacity(0.42),
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPackageCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tt('Detail Paket', 'Package Detail'),
            style: AppFonts.style(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.35,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 620;

              if (isCompact) {
                return Column(
                  children: [
                    TextField(
                      controller: weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: AppFonts.style(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: primaryText,
                      ),
                      decoration: _inputDecoration(
                        label: null,
                        hint: tt('Berat paket', 'Package weight'),
                        icon: Icons.scale_outlined,
                        suffix: 'KG',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _roundButton(Icons.add_rounded, _increaseWeight),
                        const SizedBox(width: 8),
                        _roundButton(Icons.remove_rounded, _decreaseWeight),
                        const Spacer(),
                        _resetButton(),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: AppFonts.style(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: primaryText,
                      ),
                      decoration: _inputDecoration(
                        label: null,
                        hint: tt('Berat paket', 'Package weight'),
                        icon: Icons.scale_outlined,
                        suffix: 'KG',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _roundButton(Icons.add_rounded, _increaseWeight),
                  const SizedBox(width: 8),
                  _roundButton(Icons.remove_rounded, _decreaseWeight),
                  const SizedBox(width: 12),
                  _resetButton(),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                tt('Dimensi', 'Dimension'),
                style: AppFonts.style(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: primaryText,
                ),
              ),
              const SizedBox(width: 7),
              Tooltip(
                message: tt(
                  'Berat dimensi = panjang × lebar × tinggi / 6000',
                  'Dimensional weight = length × width × height / 6000',
                ),
                child: Icon(
                  Icons.help_outline_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 560;

              if (isCompact) {
                return Column(
                  children: [
                    _dimensionField(lengthController, tt('Panjang', 'Length')),
                    const SizedBox(height: 10),
                    _dimensionField(widthController, tt('Lebar', 'Width')),
                    const SizedBox(height: 10),
                    _dimensionField(heightController, tt('Tinggi', 'Height')),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: _dimensionField(
                      lengthController,
                      tt('Panjang', 'Length'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _dimensionField(
                      widthController,
                      tt('Lebar', 'Width'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _dimensionField(
                      heightController,
                      tt('Tinggi', 'Height'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            '${tt('Berat Dimensi', 'Dimensional Weight')}: ${formatKg(dimensionalWeight)}',
            style: AppFonts.style(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dimensionField(TextEditingController controller, String hintText) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: AppFonts.style(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      decoration: _inputDecoration(
        label: null,
        hint: hintText,
        suffix: 'CM',
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return _SoftHoverButton(
      onTap: onTap,
      hoverScale: 1.012,
      pressedScale: 0.975,
      builder: (hovered, pressed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: isDarkMode
                ? Colors.white.withOpacity(hovered ? 0.115 : 0.075)
                : Colors.white.withOpacity(hovered ? 0.92 : 0.76),
            shape: BoxShape.circle,
            border: Border.all(
              color: hovered
                  ? accentColor.withOpacity(0.26)
                  : isDarkMode
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.055),
              width: 0.9,
            ),
            boxShadow: hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDarkMode ? 0.20 : 0.07),
                      blurRadius: 16,
                      spreadRadius: -10,
                      offset: const Offset(0, 9),
                    ),
                  ]
                : [],
          ),
          child: Icon(
            icon,
            color: hovered ? primaryText : secondaryText,
            size: 22,
          ),
        );
      },
    );
  }

  Widget _resetButton() {
    return _SoftHoverButton(
      onTap: _resetForm,
      hoverScale: 1.010,
      pressedScale: 0.985,
      builder: (hovered, pressed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: hovered
                ? accentColor.withOpacity(0.96)
                : accentColor.withOpacity(0.90),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withOpacity(isDarkMode ? 0.06 : 0.18),
              width: 0.8,
            ),
            boxShadow: hovered
                ? [
                    BoxShadow(
                      color: accentColor.withOpacity(0.22),
                      blurRadius: 16,
                      spreadRadius: -8,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: accentColor.withOpacity(0.12),
                      blurRadius: 12,
                      spreadRadius: -9,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Reset',
                style: AppFonts.style(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildServiceSelector() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.075),
                      Colors.white.withOpacity(0.035),
                    ]
                  : [
                      Colors.white.withOpacity(0.74),
                      Colors.white.withOpacity(0.48),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.075)
                  : Colors.white.withOpacity(0.82),
              width: 0.85,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 560;

              if (isCompact) {
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: services.keys.map(_serviceButton).toList(),
                );
              }

              return Row(
                children: services.keys.map((key) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: key == services.keys.first ? 0 : 5,
                        right: key == services.keys.last ? 0 : 5,
                      ),
                      child: _serviceButton(key),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _serviceButton(String key) {
    final service = services[key]!;
    final selected = selectedService == key;
    final color = service['color'] as Color;

    return _SoftHoverButton(
      onTap: () {
        setState(() {
          selectedService = key;
          hasChecked = false;
        });
      },
      hoverScale: 1.006,
      pressedScale: 0.992,
      builder: (hovered, pressed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 190),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            color: selected
                ? color.withOpacity(isDarkMode ? 0.18 : 0.105)
                : hovered
                    ? isDarkMode
                        ? Colors.white.withOpacity(0.070)
                        : Colors.white.withOpacity(0.68)
                    : isDarkMode
                        ? Colors.white.withOpacity(0.035)
                        : Colors.white.withOpacity(0.45),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? color.withOpacity(0.42)
                  : hovered
                      ? isDarkMode
                          ? Colors.white.withOpacity(0.105)
                          : Colors.white.withOpacity(0.90)
                      : isDarkMode
                          ? Colors.white.withOpacity(0.050)
                          : Colors.white.withOpacity(0.58),
              width: 0.85,
            ),
            boxShadow: selected || hovered
                ? [
                    BoxShadow(
                      color: (selected ? color : Colors.black).withOpacity(
                        selected
                            ? isDarkMode
                                ? 0.12
                                : 0.075
                            : isDarkMode
                                ? 0.12
                                : 0.045,
                      ),
                      blurRadius: selected ? 16 : 14,
                      spreadRadius: -10,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                service['icon'] as IconData,
                color: selected ? color : secondaryText,
                size: 18,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  serviceName(key),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                    color: selected ? primaryText : secondaryText,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(isDarkMode ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              color: accentColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              tt(
                'Pilih rute, isi berat paket, lalu tekan Cek untuk melihat total ongkir.',
                'Choose route, fill package weight, then press Check to see shipping cost.',
              ),
              style: AppFonts.style(
                fontSize: 14.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _summaryRow(tt('Rute', 'Route'), routeText),
          _divider(),
          _summaryRow(tt('Layanan', 'Service'), serviceName(selectedService)),
          _divider(),
          _summaryRow(
            tt('Berat aktual', 'Actual weight'),
            formatKg(actualWeight),
          ),
          _divider(),
          _summaryRow(
            tt('Berat tagihan', 'Billable weight'),
            formatKg(billableWeight),
          ),
          _divider(),
          _summaryRow(tt('Estimasi', 'Estimate'), etaText(selectedService)),
          _divider(),
          _summaryRow(
            'Total',
            formatRupiah(totalCost),
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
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
            style: AppFonts.style(
              fontSize: highlight ? 21 : 14,
              fontWeight: highlight ? FontWeight.w900 : FontWeight.w800,
              height: 1.3,
              color: highlight ? accentColor : primaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      height: 1,
      color: isDarkMode
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.04),
    );
  }

  Widget _checkButton() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: _HoverMiniButton(
          onTap: _checkCost,
          hoverScale: 1.008,
          pressedScale: 0.992,
          child: Container(
            width: double.infinity,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.22),
                  blurRadius: 18,
                  spreadRadius: -10,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Text(
              tt('Cek', 'Check'),
              style: AppFonts.style(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultArea() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: hasChecked
          ? _buildSummaryCard()
          : _buildPlaceholderCard(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildRouteCard(),
            const SizedBox(height: 12),
            _buildPackageCard(),
            const SizedBox(height: 12),
            _buildServiceSelector(),
            const SizedBox(height: 18),
            _checkButton(),
            const SizedBox(height: 14),
            _buildResultArea(),
          ],
        ),
      ),
    );
  }
}

class _SoftHoverButton extends StatefulWidget {
  final Widget Function(bool hovered, bool pressed) builder;
  final VoidCallback? onTap;
  final double hoverScale;
  final double pressedScale;

  const _SoftHoverButton({
    required this.builder,
    required this.onTap,
    this.hoverScale = 1.012,
    this.pressedScale = 0.975,
  });

  @override
  State<_SoftHoverButton> createState() => _SoftHoverButtonState();
}

class _SoftHoverButtonState extends State<_SoftHoverButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed
        ? widget.pressedScale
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
          scale: scale,
          duration: const Duration(milliseconds: 145),
          curve: Curves.easeOutCubic,
          child: widget.builder(_isHovered, _isPressed),
        ),
      ),
    );
  }
}

class _HoverMiniButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double hoverScale;
  final double pressedScale;

  const _HoverMiniButton({
    required this.child,
    required this.onTap,
    this.hoverScale = 1.02,
    this.pressedScale = 0.97,
  });

  @override
  State<_HoverMiniButton> createState() => _HoverMiniButtonState();
}

class _HoverMiniButtonState extends State<_HoverMiniButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed
        ? widget.pressedScale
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
          scale: scale,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
