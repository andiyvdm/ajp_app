import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_fonts.dart';

class MoreInfoScreen extends StatefulWidget {
  final String Function(String) tr;

  const MoreInfoScreen({
    super.key,
    required this.tr,
  });

  @override
  State<MoreInfoScreen> createState() => _MoreInfoScreenState();
}

class _MoreInfoScreenState extends State<MoreInfoScreen> {
  final List<Map<String, dynamic>> serviceItems = const [
    {
      'title_id': 'Reguler',
      'title_en': 'Regular',
      'desc_id':
          'Layanan standar untuk pengiriman harian. Tarif akhir menyesuaikan rute, berat, dan area tujuan.',
      'desc_en':
          'Standard daily shipment service. Final fee depends on route, weight, and destination area.',
      'price_id': 'Mulai Rp 8.000 / KG',
      'price_en': 'From Rp 8.000 / KG',
      'meta_id': '2 - 4 Hari • Min 1 KG • Max 30 KG',
      'meta_en': '2 - 4 Days • Min 1 KG • Max 30 KG',
      'icon': Icons.local_shipping_rounded,
      'color': Color(0xFFFF3B30),
    },
    {
      'title_id': 'Ekspres',
      'title_en': 'Express',
      'desc_id':
          'Layanan prioritas untuk paket mendesak. Tarif lebih tinggi karena proses lebih cepat.',
      'desc_en':
          'Priority service for urgent packages. Higher fee because the process is faster.',
      'price_id': 'Mulai Rp 18.000 / KG',
      'price_en': 'From Rp 18.000 / KG',
      'meta_id': '1 Hari • Min 1 KG • Max 15 KG',
      'meta_en': '1 Day • Min 1 KG • Max 15 KG',
      'icon': Icons.flash_on_rounded,
      'color': Color(0xFFFF9500),
    },
    {
      'title_id': 'Ekonomi',
      'title_en': 'Economy',
      'desc_id':
          'Layanan ekonomis untuk pengiriman yang tidak terlalu mendesak dengan estimasi lebih lama.',
      'desc_en':
          'Economical service for less urgent shipments with longer estimate.',
      'price_id': 'Mulai Rp 5.000 / KG',
      'price_en': 'From Rp 5.000 / KG',
      'meta_id': '4 - 7 Hari • Min 1 KG • Max 20 KG',
      'meta_en': '4 - 7 Days • Min 1 KG • Max 20 KG',
      'icon': Icons.savings_outlined,
      'color': Color(0xFF34C759),
    },
    {
      'title_id': 'Kargo',
      'title_en': 'Cargo',
      'desc_id':
          'Layanan untuk barang besar dan berat. Cocok untuk paket volume besar atau berat mulai 10 KG.',
      'desc_en':
          'Service for large and heavy goods. Suitable for large-volume or heavy packages starting from 10 KG.',
      'price_id': 'Mulai Rp 25.000 / KG',
      'price_en': 'From Rp 25.000 / KG',
      'meta_id': '3 - 10 Hari • Min 10 KG',
      'meta_en': '3 - 10 Days • Min 10 KG',
      'icon': Icons.inventory_2_rounded,
      'color': Color(0xFF5856D6),
    },
  ];

  final List<Map<String, dynamic>> flowItems = const [
    {
      'title_id': 'Buat Order',
      'title_en': 'Create Order',
      'desc_id': 'Pilih layanan, isi data pengirim, penerima, berat, dan catatan.',
      'desc_en': 'Choose service, fill sender, recipient, weight, and notes.',
      'icon': Icons.edit_note_rounded,
    },
    {
      'title_id': 'Scan Barcode',
      'title_en': 'Scan Barcode',
      'desc_id': 'Barcode order muncul 20 detik untuk proses scan admin.',
      'desc_en': 'Order barcode appears for 20 seconds for admin scanning.',
      'icon': Icons.qr_code_2_rounded,
    },
    {
      'title_id': 'Tracking',
      'title_en': 'Tracking',
      'desc_id': 'Pantau status dan posisi kurir berdasarkan rute pengiriman.',
      'desc_en': 'Monitor courier status and position based on shipment route.',
      'icon': Icons.route_rounded,
    },
    {
      'title_id': 'Rating',
      'title_en': 'Rating',
      'desc_id': 'Beri penilaian setelah order selesai sebagai feedback layanan.',
      'desc_en': 'Give a rating after order completion as service feedback.',
      'icon': Icons.star_rounded,
    },
  ];

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0F1115) : const Color(0xFFF5F5F7);

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white70 : const Color(0xFF6E6E73);

  Color get accentColor => const Color(0xFFFF3B30);

  String get currentLanguageCode {
    return widget.tr('home') == 'Home' ? 'en' : 'id';
  }

  String tt(String id, String en) {
    return currentLanguageCode == 'en' ? en : id;
  }

  String localized(Map<String, dynamic> item, String key) {
    final suffix = currentLanguageCode == 'en' ? '_en' : '_id';
    return item['$key$suffix'] as String;
  }

  Widget _glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    double radius = 28,
    VoidCallback? onTap,
  }) {
    final card = ClipRRect(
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
                      Colors.white.withOpacity(0.095),
                      Colors.white.withOpacity(0.052),
                      Colors.white.withOpacity(0.030),
                    ]
                  : [
                      Colors.white.withOpacity(0.92),
                      Colors.white.withOpacity(0.74),
                      Colors.white.withOpacity(0.58),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.105)
                  : Colors.white.withOpacity(0.90),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.18)
                    : Colors.black.withOpacity(0.040),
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

    if (onTap == null) return card;

    return _HoverMiniButton(
      onTap: onTap,
      hoverScale: 1.006,
      pressedScale: 0.985,
      child: card,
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
            tt('Info Lainnya', 'More Info'),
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

  Widget _buildAboutCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withOpacity(isDarkMode ? 0.24 : 0.14),
                  Colors.white.withOpacity(isDarkMode ? 0.06 : 0.44),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withOpacity(isDarkMode ? 0.08 : 0.70),
                width: 0.8,
              ),
            ),
            child: const Icon(
              Icons.local_shipping_rounded,
              color: Color(0xFFFF3B30),
              size: 34,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AJP Access',
                  style: AppFonts.style(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tt(
                    'Platform layanan pengiriman dengan fitur order, cek ongkir, drop point, tracking, barcode admin, dan rating pelanggan.',
                    'A shipping service platform with order, shipping fee, drop point, tracking, admin barcode, and customer rating features.',
                  ),
                  style: AppFonts.style(
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTariffNoteCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: accentColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tt(
                'Catatan tarif: nominal per KG di bawah adalah harga awal. Total ongkir dapat berubah mengikuti rute asal-tujuan, berat paket, jenis layanan, dan kebijakan area pengiriman.',
                'Tariff note: the per-KG fee below is a starting price. Final shipping cost may change based on origin-destination route, package weight, service type, and delivery area policy.',
              ),
              style: AppFonts.style(
                fontSize: 13.5,
                height: 1.42,
                fontWeight: FontWeight.w600,
                color: secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _statItem('4', tt('Layanan', 'Services'), Icons.dashboard_rounded),
          _statDivider(),
          _statItem('20s', tt('Barcode', 'Barcode'), Icons.qr_code_rounded),
          _statDivider(),
          _statItem('Java', tt('Area Operasi', 'Service Area'), Icons.map_rounded),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: accentColor, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppFonts.style(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppFonts.style(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 44,
      color: isDarkMode
          ? Colors.white.withOpacity(0.08)
          : Colors.black.withOpacity(0.05),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
      child: Text(
        text,
        style: AppFonts.style(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.35,
          color: primaryText,
        ),
      ),
    );
  }

  Widget _serviceCard(Map<String, dynamic> item) {
    final color = item['color'] as Color;

    return _glassCard(
      radius: 26,
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;

          final textContent = Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localized(item, 'title'),
                  style: AppFonts.style(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  localized(item, 'desc'),
                  style: AppFonts.style(
                    fontSize: 13.5,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  localized(item, 'meta'),
                  style: AppFonts.style(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          );

          final priceChip = Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(isDarkMode ? 0.18 : 0.10),
                  Colors.white.withOpacity(isDarkMode ? 0.04 : 0.50),
                ],
              ),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: color.withOpacity(isDarkMode ? 0.22 : 0.16),
              ),
            ),
            child: Text(
              localized(item, 'price'),
              style: AppFonts.style(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          );

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(isDarkMode ? 0.20 : 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  item['icon'] as IconData,
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              textContent,
              if (!compact) ...[
                const SizedBox(width: 10),
                priceChip,
              ],
              if (compact) ...[
                const SizedBox(width: 0),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _flowCard(Map<String, dynamic> item, int index) {
    return _glassCard(
      radius: 26,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withOpacity(isDarkMode ? 0.20 : 0.10),
                  Colors.white.withOpacity(isDarkMode ? 0.055 : 0.42),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(isDarkMode ? 0.07 : 0.62),
              ),
            ),
            child: Text(
              '${index + 1}',
              style: AppFonts.style(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: accentColor,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Icon(
            item['icon'] as IconData,
            color: secondaryText,
            size: 23,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localized(item, 'title'),
                  style: AppFonts.style(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  localized(item, 'desc'),
                  style: AppFonts.style(
                    fontSize: 13.5,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalCard() {
    return _glassCard(
      radius: 30,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _legalTile(
            icon: Icons.privacy_tip_outlined,
            title: tt('Kebijakan Privasi', 'Privacy Policy'),
            subtitle: tt(
              'Penggunaan data akun, order, alamat, dan tracking.',
              'Use of account, order, address, and tracking data.',
            ),
            onTap: () => _showInfoDialog(
              icon: Icons.privacy_tip_outlined,
              title: tt('Kebijakan Privasi', 'Privacy Policy'),
              content: [
                tt(
                  'AJP Access menggunakan data pengguna untuk membuat order, menghitung ongkir, menyimpan riwayat pengiriman, dan menampilkan status tracking.',
                  'AJP Access uses user data to create orders, calculate shipping fees, store shipment history, and display tracking status.',
                ),
                tt(
                  'Data yang dipakai meliputi nama, nomor telepon, alamat asal, alamat tujuan, berat paket, layanan pengiriman, nomor resi, dan catatan pengiriman.',
                  'The data includes name, phone number, origin address, destination address, package weight, shipping service, tracking number, and shipment notes.',
                ),
                tt(
                  'Data tidak ditampilkan ke pihak lain di dalam aplikasi, kecuali diperlukan untuk proses pengiriman, admin, dan pelacakan order.',
                  'Data is not shown to other parties in the app except when needed for shipment processing, admin handling, and order tracking.',
                ),
              ],
            ),
          ),
          _thinDivider(),
          _legalTile(
            icon: Icons.description_outlined,
            title: tt('Syarat & Ketentuan', 'Terms & Conditions'),
            subtitle: tt(
              'Ketentuan order, barcode, tarif, dan tanggung jawab pengguna.',
              'Terms for order, barcode, fee, and user responsibility.',
            ),
            onTap: () => _showInfoDialog(
              icon: Icons.description_outlined,
              title: tt('Syarat & Ketentuan', 'Terms & Conditions'),
              content: [
                tt(
                  'Pengguna wajib mengisi data pengirim, penerima, dan berat paket dengan benar sebelum membuat order.',
                  'Users must fill sender, recipient, and package weight data correctly before creating an order.',
                ),
                tt(
                  'Tarif yang ditampilkan adalah estimasi awal dan dapat menyesuaikan rute, berat aktual, jenis layanan, serta kebijakan area pengiriman.',
                  'Displayed fees are initial estimates and may adjust based on route, actual weight, service type, and delivery area policy.',
                ),
                tt(
                  'Barcode order digunakan untuk proses scan admin. Setelah order tercatat, nomor resi dapat digunakan untuk tracking.',
                  'Order barcode is used for admin scanning. After the order is recorded, the tracking number can be used for tracking.',
                ),
                tt(
                  'Pengguna bertanggung jawab memastikan paket tidak melanggar ketentuan pengiriman dan data tujuan dapat dihubungi.',
                  'Users are responsible for ensuring the package does not violate shipping rules and the destination contact is reachable.',
                ),
              ],
            ),
          ),
          _thinDivider(),
          _legalTile(
            icon: Icons.info_outline_rounded,
            title: tt('Versi Aplikasi', 'App Version'),
            subtitle: 'AJP Access 1.0.0',
            onTap: () => _showInfoDialog(
              icon: Icons.info_outline_rounded,
              title: tt('Versi Aplikasi', 'App Version'),
              content: [
                'AJP Access 1.0.0',
                tt(
                  'Fitur aktif: buat pengiriman, cek ongkir, drop point, tracking, barcode order, rating, bantuan, dan informasi aplikasi.',
                  'Active features: create shipment, shipping fee check, drop point, tracking, order barcode, rating, help, and app information.',
                ),
                tt(
                  'Area layanan yang digunakan pada aplikasi ini berfokus pada kota/kabupaten di Pulau Jawa.',
                  'The service area used in this app focuses on cities/regencies across Java Island.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legalTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _HoverMiniButton(
      onTap: onTap,
      hoverScale: 1.004,
      pressedScale: 0.985,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: accentColor, size: 23),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.style(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppFonts.style(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.chevron_right_rounded,
              color: secondaryText,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showInfoDialog({
    required IconData icon,
    required String title,
    required List<String> content,
  }) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(isDarkMode ? 0.30 : 0.12),
      builder: (dialogContext) {
        return Dialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 560),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDarkMode
                        ? [
                            Colors.white.withOpacity(0.14),
                            Colors.white.withOpacity(0.065),
                            Colors.black.withOpacity(0.10),
                          ]
                        : [
                            Colors.white.withOpacity(0.96),
                            Colors.white.withOpacity(0.80),
                            Colors.white.withOpacity(0.62),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(
                              isDarkMode ? 0.18 : 0.10,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            icon,
                            color: accentColor,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            title,
                            style: AppFonts.style(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                              color: primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: List.generate(content.length, (index) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: index == content.length - 1 ? 0 : 10,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    margin: const EdgeInsets.only(top: 7),
                                    decoration: BoxDecoration(
                                      color: accentColor.withOpacity(0.86),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      content[index],
                                      style: AppFonts.style(
                                        fontSize: 14,
                                        height: 1.42,
                                        fontWeight: FontWeight.w500,
                                        color: secondaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          tt('Tutup', 'Close'),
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
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _thinDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: isDarkMode
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.04),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildAboutCard(),
                const SizedBox(height: 12),
                _buildStatsCard(),
                const SizedBox(height: 12),
                _buildTariffNoteCard(),
                _sectionTitle(tt('Layanan Pengiriman', 'Shipping Services')),
                ...List.generate(serviceItems.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == serviceItems.length - 1 ? 0 : 12,
                    ),
                    child: _serviceCard(serviceItems[index]),
                  );
                }),
                _sectionTitle(tt('Alur Aplikasi', 'App Flow')),
                ...List.generate(flowItems.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == flowItems.length - 1 ? 0 : 12,
                    ),
                    child: _flowCard(flowItems[index], index),
                  );
                }),
                _sectionTitle(tt('Legal & Aplikasi', 'Legal & App')),
                _buildLegalCard(),
              ],
            ),
          ),
        ],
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
          duration: const Duration(milliseconds: 145),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
