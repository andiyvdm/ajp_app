import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';

class BarcodeScannerScreen extends StatefulWidget {
  final String Function(String) tr;

  const BarcodeScannerScreen({
    super.key,
    required this.tr,
  });

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController controller = MobileScannerController();

  bool _hasScanned = false;
  bool _hasShownScanHint = false;

  Timer? _scanHintTimer;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  String get currentLanguageCode {
    return widget.tr("home") == "Home" ? "en" : "id";
  }

  String tx(String id, String en) {
    return currentLanguageCode == "en" ? en : id;
  }

  @override
  void initState() {
    super.initState();

    _scanHintTimer = Timer(const Duration(seconds: 8), () {
      if (!mounted) return;
      if (_hasScanned || _hasShownScanHint) return;

      _hasShownScanHint = true;

      AppNotification.error(
        context,
        tx(
          "Barcode belum terbaca. Pastikan kode berada di dalam frame.",
          "Barcode not detected yet. Make sure the code is inside the frame.",
        ),
      );
    });
  }

  @override
  void dispose() {
    _scanHintTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  void _handleBarcode(String code) {
    if (_hasScanned) return;

    final cleanedCode = code.trim();

    if (cleanedCode.isEmpty) {
      AppNotification.error(
        context,
        tx(
          "Barcode tidak valid. Coba scan ulang.",
          "Invalid barcode. Please scan again.",
        ),
      );
      return;
    }

    setState(() {
      _hasScanned = true;
    });

    _scanHintTimer?.cancel();

    Navigator.pop(context, cleanedCode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          tx("Scan Resi", "Scan Receipt"),
          style: AppFonts.style(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (_hasScanned) return;

              final barcodes = capture.barcodes;

              if (barcodes.isEmpty) return;

              final value = barcodes.first.rawValue;

              if (value == null || value.trim().isEmpty) {
                AppNotification.error(
                  context,
                  tx(
                    "Barcode tidak valid. Coba scan ulang.",
                    "Invalid barcode. Please scan again.",
                  ),
                );
                return;
              }

              _handleBarcode(value);
            },
          ),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0xFFFF3B30),
                  width: 3,
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 42,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withOpacity(0.16),
                ),
              ),
              child: Text(
                tx(
                  "Arahkan kamera ke barcode atau QR resi pengiriman.",
                  "Point the camera at the shipment barcode or QR code.",
                ),
                textAlign: TextAlign.center,
                style: AppFonts.style(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}