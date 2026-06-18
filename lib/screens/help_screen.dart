import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';

class HelpScreen extends StatefulWidget {
  final String Function(String) tr;

  const HelpScreen({
    super.key,
    required this.tr,
  });

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final TextEditingController searchController = TextEditingController();
  String selectedCategory = 'all';

  final List<Map<String, dynamic>> categories = const [
    {
      'key': 'all',
      'title_id': 'Semua',
      'title_en': 'All',
      'icon': Icons.grid_view_rounded,
    },
    {
      'key': 'shipment',
      'title_id': 'Pengiriman',
      'title_en': 'Shipment',
      'icon': Icons.local_shipping_rounded,
    },
    {
      'key': 'service',
      'title_id': 'Layanan',
      'title_en': 'Service',
      'icon': Icons.dashboard_customize_rounded,
    },
    {
      'key': 'tracking',
      'title_id': 'Tracking',
      'title_en': 'Tracking',
      'icon': Icons.location_searching_rounded,
    },
    {
      'key': 'payment',
      'title_id': 'Pembayaran',
      'title_en': 'Payment',
      'icon': Icons.payments_outlined,
    },
    {
      'key': 'account',
      'title_id': 'Akun',
      'title_en': 'Account',
      'icon': Icons.person_outline_rounded,
    },
  ];

  final List<Map<String, dynamic>> faqs = const [
    {
      'category': 'shipment',
      'question_id': 'Bagaimana cara membuat order pengiriman?',
      'question_en': 'How do I create a shipment order?',
      'answer_id':
          'Masuk ke menu Buat Pengiriman, isi data pengirim dan penerima, pilih metode Pickup atau Dropoff, isi berat paket, setujui syarat dan ketentuan, lalu tekan Order.',
      'answer_en':
          'Open Create Shipment, fill in sender and recipient data, choose Pickup or Dropoff, enter package weight, agree to the terms, then press Order.',
    },
    {
      'category': 'shipment',
      'question_id': 'Apa bedanya Pickup dan Dropoff?',
      'question_en': 'What is the difference between Pickup and Dropoff?',
      'answer_id':
          'Pickup berarti paket dijemput oleh kurir ke lokasi pengirim. Dropoff berarti pengirim mengantar paket ke drop point AJP Access terdekat.',
      'answer_en':
          'Pickup means the courier collects the package from the sender location. Dropoff means the sender brings the package to the nearest AJP Access drop point.',
    },
    {
      'category': 'shipment',
      'question_id': 'Kenapa harus mengisi kota pengirim dan penerima?',
      'question_en': 'Why do I need to fill sender and recipient cities?',
      'answer_id':
          'Kota pengirim dan penerima dipakai untuk membentuk rute pengiriman, menghitung estimasi, dan menampilkan posisi tracking sesuai asal-tujuan.',
      'answer_en':
          'Sender and recipient cities are used to create the shipment route, calculate estimates, and show tracking location based on origin-destination.',
    },
    {
      'category': 'shipment',
      'question_id': 'Barcode order digunakan untuk apa?',
      'question_en': 'What is the order barcode used for?',
      'answer_id':
          'Barcode digunakan admin untuk memindai order. Setelah barcode selesai diproses, order tercatat dan nomor resi dapat digunakan untuk tracking.',
      'answer_en':
          'The barcode is used by admin to scan the order. After processing, the order is recorded and the tracking number can be used for tracking.',
    },
    {
      'category': 'service',
      'question_id': 'Apa saja jenis layanan AJP Access?',
      'question_en': 'What service types does AJP Access provide?',
      'answer_id':
          'AJP Access menyediakan Reguler, Ekspres, Ekonomi, dan Kargo. Setiap layanan memiliki estimasi, harga awal, dan batas berat yang berbeda.',
      'answer_en':
          'AJP Access provides Regular, Express, Economy, and Cargo. Each service has different estimates, starting prices, and weight limits.',
    },
    {
      'category': 'service',
      'question_id': 'Apakah harga per KG sama untuk semua rute?',
      'question_en': 'Is the per-KG price the same for all routes?',
      'answer_id':
          'Tidak selalu. Harga per KG yang ditampilkan adalah harga awal. Total ongkir tetap dapat menyesuaikan rute asal-tujuan, berat, layanan, dan area pengiriman.',
      'answer_en':
          'Not always. The displayed per-KG price is a starting price. Final cost may still adjust based on route, weight, service type, and delivery area.',
    },
    {
      'category': 'service',
      'question_id': 'Kapan sebaiknya memilih Kargo?',
      'question_en': 'When should I choose Cargo?',
      'answer_id':
          'Kargo cocok untuk barang besar atau berat dengan minimal 10 KG. Estimasi lebih panjang, tetapi lebih sesuai untuk paket volume besar.',
      'answer_en':
          'Cargo is suitable for large or heavy goods starting from 10 KG. The estimate is longer, but it is better for large-volume packages.',
    },
    {
      'category': 'tracking',
      'question_id': 'Bagaimana cara melacak paket?',
      'question_en': 'How do I track a package?',
      'answer_id':
          'Masuk ke menu Tracking, masukkan nomor resi, lalu tekan cari atau Enter. Aplikasi akan menampilkan status, rute, dan posisi kurir.',
      'answer_en':
          'Open Tracking, enter the tracking number, then press search or Enter. The app will show status, route, and courier location.',
    },
    {
      'category': 'tracking',
      'question_id': 'Kenapa posisi tracking berubah bertahap?',
      'question_en': 'Why does the tracking location update step by step?',
      'answer_id':
          'Posisi tracking mengikuti pembaruan rute pengiriman. Setiap update memindahkan posisi kurir ke titik berikutnya sesuai rute asal-tujuan.',
      'answer_en':
          'Tracking position follows shipment route updates. Each update moves the courier to the next point based on the origin-destination route.',
    },
    {
      'category': 'tracking',
      'question_id': 'Apa arti status Out for Delivery?',
      'question_en': 'What does Out for Delivery mean?',
      'answer_id':
          'Out for Delivery berarti paket sudah dibawa kurir dan sedang dalam proses pengantaran menuju alamat penerima.',
      'answer_en':
          'Out for Delivery means the package is already with the courier and is being delivered to the recipient address.',
    },
    {
      'category': 'payment',
      'question_id': 'Bagaimana total ongkir dihitung?',
      'question_en': 'How is the shipping fee calculated?',
      'answer_id':
          'Total ongkir dihitung dari berat paket yang dibulatkan ke atas, lalu dikalikan tarif layanan. Hasil akhirnya tetap dapat mengikuti rute dan area tujuan.',
      'answer_en':
          'The shipping fee is calculated from the package weight rounded up, multiplied by the service fee. The final result may still follow route and destination area.',
    },
    {
      'category': 'payment',
      'question_id': 'Apa itu berat tagihan?',
      'question_en': 'What is billable weight?',
      'answer_id':
          'Berat tagihan adalah berat yang dipakai untuk menghitung ongkir. Jika berat paket desimal, sistem membulatkan ke atas.',
      'answer_en':
          'Billable weight is the weight used to calculate shipping fees. If the package weight is decimal, the system rounds it up.',
    },
    {
      'category': 'payment',
      'question_id': 'Apakah pembayaran langsung dilakukan di aplikasi?',
      'question_en': 'Is payment made directly in the app?',
      'answer_id':
          'Pada alur aplikasi ini, total ongkir ditampilkan saat order dibuat. Pembayaran dapat dikonfirmasi melalui admin atau prosedur operasional AJP Access.',
      'answer_en':
          'In this app flow, the shipping total is shown when the order is created. Payment can be confirmed through admin or AJP Access operational procedures.',
    },
    {
      'category': 'account',
      'question_id': 'Bagaimana cara masuk ke akun?',
      'question_en': 'How do I sign in to my account?',
      'answer_id':
          'Masukkan email/username dan password pada halaman login, lalu tekan Masuk atau tombol Enter pada keyboard.',
      'answer_en':
          'Enter your email/username and password on the login page, then press Sign In or the Enter key on your keyboard.',
    },
    {
      'category': 'account',
      'question_id': 'Mengapa login gagal?',
      'question_en': 'Why did sign-in fail?',
      'answer_id':
          'Login dapat gagal jika email/username atau password salah, akun belum terdaftar, atau koneksi ke server tidak tersedia.',
      'answer_en':
          'Sign-in may fail if the email/username or password is incorrect, the account is not registered, or the server connection is unavailable.',
    },
    {
      'category': 'account',
      'question_id': 'Apakah data order tersimpan di akun?',
      'question_en': 'Is order data saved to my account?',
      'answer_id':
          'Order yang berhasil dibuat akan dikaitkan dengan data pengguna sehingga riwayat dan status pengiriman dapat dibaca kembali dari sistem.',
      'answer_en':
          'Successfully created orders are linked to user data so shipment history and status can be retrieved from the system.',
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

  List<Map<String, dynamic>> get filteredFaqs {
    final query = searchController.text.trim().toLowerCase();

    return faqs.where((item) {
      final question = localized(item, 'question').toLowerCase();
      final answer = localized(item, 'answer').toLowerCase();
      final category = item['category'] as String;

      final matchCategory =
          selectedCategory == 'all' || selectedCategory == category;
      final matchSearch =
          query.isEmpty || question.contains(query) || answer.contains(query);

      return matchCategory && matchSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    searchController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  InputDecoration _searchDecoration() {
    return InputDecoration(
      hintText: tt('Cari bantuan...', 'Search help...'),
      prefixIcon: Icon(
        Icons.search_rounded,
        color: secondaryText,
        size: 21,
      ),
      suffixIcon: searchController.text.trim().isEmpty
          ? null
          : IconButton(
              onPressed: () => searchController.clear(),
              icon: Icon(
                Icons.close_rounded,
                color: secondaryText,
                size: 20,
              ),
            ),
      hintStyle: AppFonts.style(
        color: secondaryText.withOpacity(0.65),
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.78),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
          width: 0.8,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
          width: 0.8,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: accentColor.withOpacity(0.55),
          width: 1.1,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? label,
    required String hint,
    IconData? icon,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              size: 20,
              color: secondaryText,
            ),
      labelStyle: AppFonts.style(
        color: secondaryText,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      hintStyle: AppFonts.style(
        color: secondaryText.withOpacity(0.65),
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.1,
      ),
      errorStyle: AppFonts.style(
        color: accentColor,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.78),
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
          color: accentColor.withOpacity(0.55),
          width: 1.1,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: accentColor.withOpacity(0.75),
          width: 1.0,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: accentColor,
          width: 1.1,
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
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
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
                      Colors.white.withOpacity(0.90),
                      Colors.white.withOpacity(0.68),
                      Colors.white.withOpacity(0.48),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.11)
                  : Colors.white.withOpacity(0.90),
              width: 0.95,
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
            tt('Bantuan', 'Help'),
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

  Widget _buildHeroCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(isDarkMode ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: Color(0xFFFF3B30),
              size: 31,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tt('Pusat Bantuan AJP Access', 'AJP Access Help Center'),
                  style: AppFonts.style(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.55,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tt(
                    'Temukan panduan order, layanan, tracking, pembayaran, dan akun.',
                    'Find guides for orders, services, tracking, payment, and account.',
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

  Widget _buildSearchAndCategory() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            cursorColor: accentColor,
            style: AppFonts.style(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
            decoration: _searchDecoration(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (context, index) {
                final item = categories[index];
                final selected = selectedCategory == item['key'];

                return _categoryChip(
                  icon: item['icon'] as IconData,
                  label: localized(item, 'title'),
                  selected: selected,
                  onTap: () {
                    setState(() {
                      selectedCategory = item['key'] as String;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return _HoverMiniButton(
      onTap: onTap,
      hoverScale: 1.008,
      pressedScale: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withOpacity(isDarkMode ? 0.22 : 0.12)
              : isDarkMode
                  ? Colors.white.withOpacity(0.055)
                  : Colors.white.withOpacity(0.66),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? accentColor.withOpacity(0.38)
                : isDarkMode
                    ? Colors.white.withOpacity(0.07)
                    : Colors.white.withOpacity(0.82),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? accentColor : secondaryText,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: AppFonts.style(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                color: selected ? primaryText : secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _contactButton(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'Live Chat',
              onTap: _openLiveChatSheet,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _contactButton(
              icon: Icons.email_outlined,
              label: 'Email',
              onTap: _openEmailSupportSheet,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _contactButton(
              icon: Icons.call_outlined,
              label: 'Call',
              onTap: _openCallSupportSheet,
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return _HoverMiniButton(
      onTap: onTap,
      hoverScale: 1.010,
      pressedScale: 0.985,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDarkMode
                    ? [
                        Colors.white.withOpacity(0.09),
                        Colors.white.withOpacity(0.05),
                      ]
                    : [
                        Colors.white.withOpacity(0.85),
                        Colors.white.withOpacity(0.62),
                      ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.92),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDarkMode
                      ? Colors.black.withOpacity(0.12)
                      : Colors.black.withOpacity(0.03),
                  blurRadius: 18,
                  spreadRadius: -12,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: accentColor, size: 21),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: AppFonts.style(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: primaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaqList() {
    final items = filteredFaqs;

    if (items.isEmpty) {
      return _glassCard(
        radius: 30,
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, color: secondaryText, size: 40),
            const SizedBox(height: 12),
            Text(
              tt('Bantuan tidak ditemukan', 'Help not found'),
              style: AppFonts.style(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tt(
                'Coba gunakan kata kunci atau kategori lain.',
                'Try another keyword or category.',
              ),
              textAlign: TextAlign.center,
              style: AppFonts.style(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: secondaryText,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(items.length, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 12),
          child: _faqCard(items[index]),
        );
      }),
    );
  }

  Widget _faqCard(Map<String, dynamic> item) {
    return _glassCard(
      radius: 26,
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          iconColor: accentColor,
          collapsedIconColor: secondaryText,
          title: Text(
            localized(item, 'question'),
            style: AppFonts.style(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: primaryText,
            ),
          ),
          children: [
            Text(
              localized(item, 'answer'),
              style: AppFonts.style(
                fontSize: 14,
                height: 1.42,
                fontWeight: FontWeight.w500,
                color: secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _customerCareReply(String message) {
    final text = message.toLowerCase();

    if (text.contains('resi') ||
        text.contains('tracking') ||
        text.contains('lacak') ||
        text.contains('paket')) {
      return tt(
        'Baik, untuk pengecekan paket silakan siapkan nomor resi. Kamu juga bisa masuk ke menu Tracking, lalu masukkan nomor resi agar status dan posisi kurir tampil otomatis.',
        'Sure, for package checking please prepare the tracking number. You can also open Tracking and enter the tracking number to see the shipment status and courier position automatically.',
      );
    }

    if (text.contains('ongkir') ||
        text.contains('harga') ||
        text.contains('tarif') ||
        text.contains('biaya')) {
      return tt(
        'Untuk estimasi ongkir, silakan gunakan menu Cek Ongkir. Tarif dapat berubah mengikuti rute asal-tujuan, berat paket, jenis layanan, dan area pengiriman.',
        'For shipping fee estimates, please use the Delivery Fee menu. The fee may change based on route, package weight, service type, and delivery area.',
      );
    }

    if (text.contains('pickup') ||
        text.contains('jemput') ||
        text.contains('kurir')) {
      return tt(
        'Untuk Pickup, pastikan data pengirim dan kota asal sudah benar. Setelah order dibuat, barcode akan diproses admin dan kurir dapat menjemput paket sesuai jadwal.',
        'For Pickup, make sure the sender data and origin city are correct. After the order is created, the barcode will be processed by admin and the courier can pick up the package according to schedule.',
      );
    }

    if (text.contains('dropoff') ||
        text.contains('drop point') ||
        text.contains('drop')) {
      return tt(
        'Untuk Dropoff, kamu bisa cek lokasi drop point terdekat melalui menu Drop Point. Bawa paket dan barcode order agar admin bisa memproses pengiriman.',
        'For Dropoff, you can check the nearest drop point through the Drop Point menu. Bring the package and order barcode so admin can process the shipment.',
      );
    }

    if (text.contains('login') ||
        text.contains('akun') ||
        text.contains('password') ||
        text.contains('masuk')) {
      return tt(
        'Untuk kendala akun, pastikan email/username dan password sudah benar. Jika masih gagal, coba cek koneksi server atau hubungi admin AJP Access.',
        'For account issues, make sure your email/username and password are correct. If it still fails, check the server connection or contact AJP Access admin.',
      );
    }

    if (text.contains('barcode') ||
        text.contains('scan') ||
        text.contains('admin')) {
      return tt(
        'Barcode order digunakan untuk proses scan admin. Pada alur aplikasi ini barcode muncul 20 detik, lalu order tercatat dan nomor resi bisa digunakan untuk tracking.',
        'The order barcode is used for admin scanning. In this app flow, the barcode appears for 20 seconds, then the order is recorded and the tracking number can be used for tracking.',
      );
    }

    return tt(
      'Maaf, saat ini Customer Care AJP Access hanya dapat membantu terkait pengiriman, ongkir, tracking, pickup, dropoff, barcode order, dan akun. Silakan tuliskan kendala pengirimanmu agar kami bisa bantu lebih tepat.',
      'Sorry, AJP Access Customer Care can currently only help with shipment, shipping fee, tracking, pickup, dropoff, order barcode, and account issues. Please describe your shipment issue so we can help more accurately.',
    );
  }

  Future<void> _openLiveChatSheet() async {
    final TextEditingController messageController = TextEditingController();

    final List<Map<String, String>> chatMessages = [
      {
        'sender': 'AJP Customer Care',
        'message': tt(
          'Halo! Customer Care AJP Access siap membantu. Silakan tulis kendala atau pertanyaanmu.',
          'Hello! AJP Access Customer Care is ready to help. Please write your issue or question.',
        ),
        'type': 'support',
      },
    ];

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        String? errorText;

        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return _supportSheetShell(
              sheetContext: sheetContext,
              title: 'Live Chat',
              icon: Icons.chat_bubble_outline_rounded,
              child: Column(
                children: [
                  ...List.generate(chatMessages.length, (index) {
                    final item = chatMessages[index];
                    final isUser = item['type'] == 'user';

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == chatMessages.length - 1 ? 0 : 10,
                      ),
                      child: _chatBubble(
                        sender: item['sender'] ?? '',
                        message: item['message'] ?? '',
                        isUser: isUser,
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  TextField(
                    controller: messageController,
                    maxLines: 3,
                    cursorColor: accentColor,
                    style: AppFonts.style(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                      color: primaryText,
                    ),
                    decoration: _inputDecoration(
                      label: null,
                      hint: tt(
                        'Tulis pesan untuk Customer Care',
                        'Write a message to Customer Care',
                      ),
                      icon: Icons.edit_note_rounded,
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _sheetActionButton(
                    label: tt('Kirim Pesan', 'Send Message'),
                    icon: Icons.send_rounded,
                    onTap: () {
                      final text = messageController.text.trim();

                      if (text.isEmpty) {
                        setSheetState(() {
                          errorText = tt(
                            'Pesan tidak boleh kosong',
                            'Message cannot be empty',
                          );
                        });
                        return;
                      }

                      setSheetState(() {
                        errorText = null;
                        chatMessages.add({
                          'sender': tt('Kamu', 'You'),
                          'message': text,
                          'type': 'user',
                        });
                        chatMessages.add({
                          'sender': 'AJP Customer Care',
                          'message': _customerCareReply(text),
                          'type': 'support',
                        });
                        messageController.clear();
                      });
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    messageController.dispose();
  }

  Widget _chatBubble({
    required String sender,
    required String message,
    required bool isUser,
  }) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.06)
                  : Colors.white.withOpacity(0.72),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.07)
                    : Colors.white.withOpacity(0.88),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sender,
                  style: AppFonts.style(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: AppFonts.style(
                    fontSize: 14,
                    height: 1.38,
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openEmailSupportSheet() async {
    const email = 'support@ajpaccess.id';

    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _supportSheetShell(
          sheetContext: sheetContext,
          title: 'Email Support',
          icon: Icons.email_outlined,
          child: Column(
            children: [
              _supportInfoRow(
                title: tt('Alamat Email', 'Email Address'),
                value: email,
                icon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: 10),
              _supportInfoRow(
                title: tt('Estimasi Balasan', 'Response Estimate'),
                value: tt(
                  'Maks. 1 x 24 jam kerja',
                  'Max. 1 x 24 working hours',
                ),
                icon: Icons.schedule_rounded,
              ),
              const SizedBox(height: 14),
              _sheetActionButton(
                label: tt('Salin Email', 'Copy Email'),
                icon: Icons.copy_rounded,
                onTap: () => Navigator.of(sheetContext).pop('copy_email'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;
    if (result == 'copy_email') {
      await Clipboard.setData(const ClipboardData(text: email));
      if (!mounted) return;
      AppNotification.show(
        context,
        message: tt('Email berhasil disalin', 'Email copied'),
        isSuccess: true,
      );
    }
  }

  Future<void> _openCallSupportSheet() async {
    const phone = '1500-257';
    const whatsapp = '+62 812-1500-257';

    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _supportSheetShell(
          sheetContext: sheetContext,
          title: tt('Call Center', 'Call Center'),
          icon: Icons.call_outlined,
          child: Column(
            children: [
              _supportInfoRow(
                title: 'Call Center',
                value: phone,
                icon: Icons.call_rounded,
              ),
              const SizedBox(height: 10),
              _supportInfoRow(
                title: 'WhatsApp',
                value: whatsapp,
                icon: Icons.chat_rounded,
              ),
              const SizedBox(height: 10),
              _supportInfoRow(
                title: tt('Jam Operasional', 'Operating Hours'),
                value: tt(
                  'Setiap hari, 08.00 - 21.00 WIB',
                  'Daily, 08:00 - 21:00 WIB',
                ),
                icon: Icons.access_time_rounded,
              ),
              const SizedBox(height: 14),
              _sheetActionButton(
                label: tt('Salin Nomor', 'Copy Number'),
                icon: Icons.copy_rounded,
                onTap: () => Navigator.of(sheetContext).pop('copy_phone'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;
    if (result == 'copy_phone') {
      await Clipboard.setData(const ClipboardData(text: phone));
      if (!mounted) return;
      AppNotification.show(
        context,
        message: tt('Nomor berhasil disalin', 'Number copied'),
        isSuccess: true,
      );
    }
  }

  Widget _supportSheetShell({
    required BuildContext sheetContext,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          decoration: BoxDecoration(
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
                      Colors.white.withOpacity(0.95),
                      Colors.white.withOpacity(0.80),
                      Colors.white.withOpacity(0.60),
                    ],
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(32),
            ),
            border: Border(
              top: BorderSide(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.12)
                    : Colors.white.withOpacity(0.96),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.22 : 0.08),
                blurRadius: 28,
                spreadRadius: -14,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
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
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(
                            isDarkMode ? 0.18 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, color: accentColor, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: AppFonts.style(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _supportInfoRow({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDarkMode
                ? Colors.white.withOpacity(0.065)
                : Colors.white.withOpacity(0.72),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.07)
                  : Colors.white.withOpacity(0.88),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: accentColor, size: 21),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppFonts.style(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: secondaryText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: AppFonts.style(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: primaryText,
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
  }

  Widget _sheetActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return _HoverMiniButton(
      onTap: onTap,
      hoverScale: 1.006,
      pressedScale: 0.985,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.22),
                blurRadius: 18,
                spreadRadius: -8,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: AppFonts.style(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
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
    final countText = tt(
      '${filteredFaqs.length} bantuan tersedia',
      '${filteredFaqs.length} help topics available',
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildHeroCard(),
            const SizedBox(height: 12),
            _buildSearchAndCategory(),
            const SizedBox(height: 12),
            _buildContactCard(),
            const SizedBox(height: 22),
            Text(
              countText,
              style: AppFonts.style(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.35,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 12),
            _buildFaqList(),
          ],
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
          duration: const Duration(milliseconds: 145),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
