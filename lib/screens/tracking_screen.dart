import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import '../services/realtime_unit_service.dart';

class TrackingScreen extends StatefulWidget {
  final String Function(String) tr;
  final String? initialReceiptNumber;

  const TrackingScreen({
    super.key,
    required this.tr,
    this.initialReceiptNumber,
  });

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final TextEditingController trackingController = TextEditingController();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _shipSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _logSub;
  String? _activeLogShipmentId;

  String trackingNumber = "";
  String currentStatusRaw = "";
  String currentStatus = "";
  String currentLocation = "";
  String estimatedTime = "";
  String exceptionMessage = "";
  String truckDriver = "";
  String truckPlate = "";
  String truckUnit = "";
  String truckPhone = "";
  String truckLocationName = "";
  String truckGps = "";
  String truckDistance = "";
  String locationUpdatedAt = "";
  String originCity = "";
  String destinationCity = "";
  String serviceType = "";

  double deliveryProgress = 0.0;

  bool _hasSearched = false;
  bool _notFound = false;
  bool _isLoading = false;

  List<Map<String, dynamic>> timeline = [];

  @override
  void initState() {
    super.initState();

    final initialCode = widget.initialReceiptNumber?.trim();

    if (initialCode != null && initialCode.isNotEmpty) {
      trackingController.text = initialCode;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _trackShipment();
      });
    }
  }

  @override
  void dispose() {
    _shipSub?.cancel();
    _logSub?.cancel();
    trackingController.dispose();
    super.dispose();
  }

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white70 : const Color(0xFF6E6E73);

  Color get tertiaryText =>
      isDarkMode ? Colors.white54 : const Color(0xFF86868B);

  Color get cardColor => isDarkMode
      ? Colors.white.withOpacity(0.075)
      : Colors.white.withOpacity(0.64);

  Color get borderColor => isDarkMode
      ? Colors.white.withOpacity(0.12)
      : Colors.white.withOpacity(0.72);

  Color get pageBackground =>
      isDarkMode ? const Color(0xFF000000) : const Color(0xFFF5F5F7);

  String get currentLanguageCode {
    return widget.tr("home") == "Home" ? "en" : "id";
  }

  String tx(String id, String en) {
    return currentLanguageCode == "en" ? en : id;
  }

  TextStyle appleStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double height = 1.18,
    double letterSpacing = -0.25,
  }) {
    return AppFonts.style(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  LatLng? _parseGps(String value) {
    final cleaned = value.trim();

    if (cleaned.isEmpty || cleaned == "-") return null;

    final parts = cleaned.split(",");

    if (parts.length != 2) return null;

    final latitude = double.tryParse(parts[0].trim());
    final longitude = double.tryParse(parts[1].trim());

    if (latitude == null || longitude == null) return null;

    return LatLng(latitude, longitude);
  }

  String _displayValue(dynamic value) {
    final text = value?.toString().trim() ?? "";
    return text.isEmpty ? "-" : text;
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _timestampText(dynamic value) {
    if (value is Timestamp) {
      return _formatDateTime(value.toDate());
    }
    return _displayValue(value);
  }

  Color _serviceColor(String value, {String status = ""}) {
    if (status == "Cancelled") return const Color(0xFF1D1D1F);
    if (status == "Delayed") return const Color(0xFFFF9500);

    final service = value.toLowerCase();

    if (service.contains("hemat") ||
        service.contains("ekonomi") ||
        service.contains("economy")) {
      return const Color(0xFF34C759);
    }

    if (service.contains("express")) {
      return const Color(0xFFFF9500);
    }

    if (service.contains("cargo") || service.contains("kargo")) {
      return const Color(0xFF5856D6);
    }

    if (service.contains("regular") || service.contains("reguler")) {
      return const Color(0xFFFF3B30);
    }

    return const Color(0xFFFF3B30);
  }

  bool _isValidCoordinate(double latitude, double longitude) {
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180 &&
        (latitude != 0 || longitude != 0);
  }

  String _coordinateText(LatLng? coordinate) {
    if (coordinate == null) return "-";
    return '${coordinate.latitude.toStringAsFixed(6)}, ${coordinate.longitude.toStringAsFixed(6)}';
  }

  String _truckGpsFromData(Map<String, dynamic> data) {
    final truckLoc = data['truck_location'];

    if (truckLoc is GeoPoint &&
        _isValidCoordinate(truckLoc.latitude, truckLoc.longitude)) {
      return '${truckLoc.latitude},${truckLoc.longitude}';
    }

    if (truckLoc is Map) {
      final rawLat = truckLoc['latitude'] ?? truckLoc['lat'];
      final rawLng = truckLoc['longitude'] ?? truckLoc['lng'];
      final latitude = double.tryParse(rawLat?.toString() ?? '');
      final longitude = double.tryParse(rawLng?.toString() ?? '');

      if (latitude != null &&
          longitude != null &&
          _isValidCoordinate(latitude, longitude)) {
        return '$latitude,$longitude';
      }
    }

    final gpsText = data['truck_gps']?.toString().trim() ?? '';
    final parsedGps = _parseGps(gpsText);
    if (parsedGps != null &&
        _isValidCoordinate(parsedGps.latitude, parsedGps.longitude)) {
      return gpsText;
    }

    final rawLat = data['truck_latitude'] ?? data['latitude'];
    final rawLng = data['truck_longitude'] ?? data['longitude'];
    final latitude = double.tryParse(rawLat?.toString() ?? '');
    final longitude = double.tryParse(rawLng?.toString() ?? '');

    if (latitude != null &&
        longitude != null &&
        _isValidCoordinate(latitude, longitude)) {
      return '$latitude,$longitude';
    }

    return '-';
  }

  bool _isBlankValue(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty || text == '-';
  }

  DateTime? _dateFromFirestore(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  bool _hasDriverUnitData(Map<String, dynamic> data) {
    return !_isBlankValue(data['truck_driver']) &&
        !_isBlankValue(data['truck_plate']) &&
        !_isBlankValue(data['truck_unit']) &&
        _truckGpsFromData(data) != '-';
  }

  bool _isFinalStatus(String status) {
    return status == 'Delivered' || status == 'Cancelled';
  }

  bool _isWaitingForScan(String status) {
    return status == 'Pending' ||
        status == 'Pickup Requested' ||
        status == 'Dropoff Requested';
  }

  int _statusStep(String status) {
    switch (status) {
      case 'Pending':
      case 'Pickup Requested':
      case 'Dropoff Requested':
        return 1;
      case 'Dropoff Processed':
      case 'Processing':
        return 2;
      case 'Picked Up':
        return 3;
      case 'In Transit':
        return 4;
      case 'Arrived at Sorting Center':
        return 5;
      case 'Out for Delivery':
        return 6;
      case 'Delivered':
        return 7;
      default:
        return 1;
    }
  }

  Map<String, dynamic> _defaultUnitAssignment(
    Map<String, dynamic> data,
    String trackingCode,
  ) {
    final originProvince = data['origin_province']?.toString().trim() ?? '';
    final destinationProvince =
        data['destination_province']?.toString().trim() ?? '';
    final routeText = [
      originProvince,
      destinationProvince,
      data['origin_city']?.toString() ?? '',
      data['destination_city']?.toString() ?? '',
      data['sender_address']?.toString() ?? '',
      data['receiver_address']?.toString() ?? '',
    ].join(' ').toLowerCase();

    if (originProvince == 'Jawa Timur' ||
        destinationProvince == 'Jawa Timur' ||
        routeText.contains('pasuruan') ||
        routeText.contains('surabaya') ||
        routeText.contains('sidoarjo') ||
        routeText.contains('malang')) {
      return {
        'driver': 'Budi Santoso',
        'phone': '081234567890',
        'unit': 'CDD Box',
        'plate': 'L 1234 AJP',
        'locationName': 'Surabaya Hub',
        'location': const GeoPoint(-7.257472, 112.752090),
        'distance': '780 km menuju tujuan',
      };
    }

    if (originProvince == 'Jawa Tengah' ||
        destinationProvince == 'Jawa Tengah' ||
        routeText.contains('semarang') ||
        routeText.contains('solo') ||
        routeText.contains('surakarta') ||
        routeText.contains('tegal')) {
      return {
        'driver': 'Agus Prasetyo',
        'phone': '082233445566',
        'unit': 'Engkel Box',
        'plate': 'H 8123 AJP',
        'locationName': 'Semarang Hub',
        'location': const GeoPoint(-6.966667, 110.416664),
        'distance': '320 km menuju tujuan',
      };
    }

    if (originProvince == 'DI Yogyakarta' ||
        destinationProvince == 'DI Yogyakarta' ||
        routeText.contains('yogyakarta') ||
        routeText.contains('sleman') ||
        routeText.contains('bantul')) {
      return {
        'driver': 'Rizky Aditya',
        'phone': '081398765432',
        'unit': 'Blind Van',
        'plate': 'AB 2045 AJP',
        'locationName': 'Yogyakarta Hub',
        'location': const GeoPoint(-7.801389, 110.364444),
        'distance': '260 km menuju tujuan',
      };
    }

    if (originProvince == 'Jawa Barat' ||
        destinationProvince == 'Jawa Barat' ||
        routeText.contains('bandung') ||
        routeText.contains('bekasi') ||
        routeText.contains('bogor') ||
        routeText.contains('depok')) {
      return {
        'driver': 'Deni Kurniawan',
        'phone': '085712345678',
        'unit': 'CDD Box',
        'plate': 'D 7812 AJP',
        'locationName': 'Bandung Hub',
        'location': const GeoPoint(-6.917464, 107.619125),
        'distance': '180 km menuju tujuan',
      };
    }

    if (originProvince == 'Banten' ||
        destinationProvince == 'Banten' ||
        routeText.contains('serang') ||
        routeText.contains('tangerang') ||
        routeText.contains('cilegon')) {
      return {
        'driver': 'Fajar Nugroho',
        'phone': '087788991122',
        'unit': 'Engkel Box',
        'plate': 'A 3477 AJP',
        'locationName': 'Serang Hub',
        'location': const GeoPoint(-6.120000, 106.150276),
        'distance': '95 km menuju tujuan',
      };
    }

    return {
      'driver': 'Andi Wijaya',
      'phone': '081122334455',
      'unit': 'CDD Box',
      'plate': 'B 9021 AJP',
      'locationName': 'Jakarta Hub',
      'location': const GeoPoint(-6.208763, 106.845599),
      'distance': '45 km menuju tujuan',
    };
  }

  Future<void> _autoAdvanceShipmentIfNeeded({
    required DocumentReference<Map<String, dynamic>> docRef,
    required Map<String, dynamic> data,
    required String trackingCode,
  }) async {
    try {
      final status = data['status']?.toString() ?? '';
      if (_isFinalStatus(status)) return;
      if (_isWaitingForScan(status)) return;

      final baseTime = _dateFromFirestore(data['scanned_at']) ??
          _dateFromFirestore(data['receipt_issued_at']) ??
          _dateFromFirestore(data['updated_at']);
      if (baseTime == null) return;

      final elapsed = DateTime.now().difference(baseTime);
      final elapsedMinutes = elapsed.inMinutes;
      final originUnitCity = _displayValue(data['origin_city']);
      Map<String, dynamic>? realtimeAssignment;

      try {
        realtimeAssignment =
            await RealtimeUnitService.assignmentForCity(originUnitCity);
      } catch (_) {
        realtimeAssignment = null;
      }

      final assignment =
          realtimeAssignment ?? _defaultUnitAssignment(data, trackingCode);

      if (elapsedMinutes >= 120 &&
          (data['auto_unit_assigned'] != true || !_hasDriverUnitData(data))) {
        final update = <String, dynamic>{
          'auto_unit_assigned': true,
          'unit_assigned_at': FieldValue.serverTimestamp(),
          'location_updated_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        };

        if (_isBlankValue(data['truck_driver'])) {
          update['truck_driver'] = assignment['driver'];
        }
        if (_isBlankValue(data['truck_phone']) &&
            _isBlankValue(data['driver_phone'])) {
          update['truck_phone'] = assignment['phone'];
        }
        if (_isBlankValue(data['truck_unit']) &&
            _isBlankValue(data['vehicle_type']) &&
            _isBlankValue(data['unit_type'])) {
          update['truck_unit'] = assignment['unit'];
        }
        if (_isBlankValue(data['truck_plate'])) {
          update['truck_plate'] = assignment['plate'];
        }
        if (_isBlankValue(data['truck_location_name']) &&
            _isBlankValue(data['unit_location'])) {
          update['truck_location_name'] = assignment['locationName'];
        }
        if (_truckGpsFromData(data) == '-') {
          update['truck_location'] = assignment['location'];
        }
        if (_isBlankValue(data['truck_distance'])) {
          update['truck_distance'] = assignment['distance'];
        }
        if (_isBlankValue(data['current_location']) &&
            _isBlankValue(data['location'])) {
          update['current_location'] = assignment['locationName'];
        }
        if (_statusStep(status) < _statusStep('Picked Up')) {
          update['status'] = 'Picked Up';
        }

        await docRef.update(update);

        if (data['auto_unit_assigned'] != true) {
          await docRef.collection('tracking_logs').add({
            'status': 'Picked Up',
            'location': assignment['locationName'],
            'description': 'Unit pengiriman sudah ditugaskan dan membawa paket.',
            'created_at': FieldValue.serverTimestamp(),
          });
        }

        return;
      }

      if (elapsedMinutes >= 180 &&
          data['auto_in_transit'] != true &&
          _statusStep(status) < _statusStep('In Transit')) {
        await docRef.update({
          'status': 'In Transit',
          'auto_in_transit': true,
          'current_location': assignment['locationName'],
          'truck_location_name': assignment['locationName'],
          'truck_location': assignment['location'],
          'location_updated_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });

        await docRef.collection('tracking_logs').add({
          'status': 'In Transit',
          'location': assignment['locationName'],
          'description': 'Paket sedang dalam perjalanan menuju kota tujuan.',
          'created_at': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      // Tracking tetap bisa dibaca meskipun update otomatis ditolak rules.
    }
  }

  String _translatedBackendText(String value) {
    final text = value.trim();

    if (text.isEmpty) return "-";
    if (currentLanguageCode != "en") return text;

    switch (text) {
      case "Lokasi truk terakhir diperbarui":
        return "Truck location was recently updated";
      case "Pengiriman berjalan normal.":
        return "Shipment is running normally.";
      case "Pengiriman mengalami sedikit keterlambatan.":
        return "Shipment is slightly delayed.";
      case "Pengiriman dibatalkan.":
        return "Shipment was cancelled.";
      case "Paket sudah sampai tujuan.":
        return "Package has arrived at the destination.";
      case "Paket sudah sampai tujuan":
        return "Package has arrived at the destination";
      case "AJP Access System":
        return "AJP Access System";
      default:
        return text;
    }
  }

  String _translatedDistance(String value) {
    final text = value.trim();

    if (text.isEmpty) return "-";
    if (currentLanguageCode != "en") return text;

    if (text.contains("km dari alamat tujuan")) {
      return text.replaceAll(
        "km dari alamat tujuan",
        "km from destination address",
      );
    }

    if (text.contains("km menuju tujuan")) {
      return text.replaceAll(
        "km menuju tujuan",
        "km to destination",
      );
    }

    if (text == "Paket sudah sampai tujuan") {
      return "Package has arrived at the destination";
    }

    return text;
  }

  String _timelineLocationText({
    required String status,
    required String location,
  }) {
    final rawLocation = location.trim();
    if (rawLocation.isNotEmpty && rawLocation != "-") {
      return rawLocation;
    }

    switch (status) {
      case "Pending":
      case "Pickup Requested":
      case "Dropoff Requested":
      case "Dropoff Processed":
      case "Processing":
        return originCity.isNotEmpty && originCity != "-" ? originCity : "AJP Counter";
      case "Picked Up":
        if (truckLocationName.isNotEmpty && truckLocationName != "-") {
          return truckLocationName;
        }
        return originCity.isNotEmpty && originCity != "-" ? originCity : "AJP Hub";
      case "In Transit":
      case "Arrived at Sorting Center":
      case "Out for Delivery":
        if (truckLocationName.isNotEmpty && truckLocationName != "-") {
          return truckLocationName;
        }
        if (currentLocation.isNotEmpty && currentLocation != "-") {
          return currentLocation;
        }
        return "Dalam perjalanan";
      case "Delivered":
        return destinationCity.isNotEmpty && destinationCity != "-"
            ? destinationCity
            : "Alamat tujuan";
      default:
        return originCity.isNotEmpty && originCity != "-" ? originCity : "AJP Access";
    }
  }

  TextStyle get fieldTextStyle => appleStyle(
        color: primaryText,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      );

  String _statusLabel(String status) {
    switch (status) {
      case "Pending":
        return tx("Menunggu", "Pending");
      case "Pickup Requested":
        return tx("Menunggu Pickup", "Pickup Requested");
      case "Dropoff Requested":
        return tx("Menunggu Dropoff", "Dropoff Requested");
      case "Dropoff Processed":
        return tx("Dropoff Diproses", "Dropoff Processed");
      case "Processing":
        return tx("Dropoff Diproses", "Dropoff Processed");
      case "Picked Up":
        return tx("Paket Dijemput", "Picked Up");
      case "In Transit":
        return tx("Dalam Perjalanan", "In Transit");
      case "Arrived at Sorting Center":
        return tx("Tiba di Fasilitas Sortir", "Arrived at Sorting Center");
      case "Out for Delivery":
        return tx("Dalam Pengantaran", "Out for Delivery");
      case "Delivered":
        return tx("Terkirim", "Delivered");
      case "Delayed":
        return tx("Tertunda", "Delayed");
      case "Cancelled":
        return tx("Dibatalkan", "Cancelled");
      default:
        return status;
    }
  }

  IconData _timelineIcon(String type) {
    switch (type) {
      case "created":
        return Icons.receipt_long_rounded;
      case "picked_up":
        return Icons.inventory_2_rounded;
      case "in_transit":
        return Icons.local_shipping_rounded;
      case "out_for_delivery":
        return Icons.location_on_rounded;
      case "delivered":
        return Icons.check_circle_rounded;
      default:
        return Icons.circle_rounded;
    }
  }

  // ✅ DIUBAH: Tidak lagi diperlukan karena GPS dibaca langsung dari Firestore
  Future<void> _simulateTruckLocation(String trackingNumber) async {
    // Tidak dipakai lagi — data GPS dibaca langsung dari Firestore
  }

  void _stopTrackingRefresh() {
    _shipSub?.cancel();
    _logSub?.cancel();
    _shipSub = null;
    _logSub = null;
    _activeLogShipmentId = null;
  }

  void _clearTracking() {
    _stopTrackingRefresh();

    setState(() {
      trackingController.clear();

      trackingNumber = "";
      currentStatusRaw = "";
      currentStatus = "";
      currentLocation = "";
      estimatedTime = "";
      exceptionMessage = "";
      serviceType = "";
      truckDriver = "";
      truckPlate = "";
      truckUnit = "";
      truckPhone = "";
      truckLocationName = "";
      truckGps = "";
      truckDistance = "";
      locationUpdatedAt = "";
      originCity = "";
      destinationCity = "";
      deliveryProgress = 0.0;

      _hasSearched = false;
      _notFound = false;
      _isLoading = false;

      timeline = [];
    });
  }

  void _handleBack() {
    _clearTracking();
    Navigator.pop(context);
  }

  Widget _hoverScaleButton({
    required Widget child,
    required VoidCallback? onTap,
    double scale = 0.985,
    Duration duration = const Duration(milliseconds: 160),
  }) {
    return _HoverScaleButton(
      onTap: onTap,
      scale: scale,
      duration: duration,
      child: child,
    );
  }

  InputDecoration _inputDecoration() {
    final hasText = trackingController.text.trim().isNotEmpty;

    return InputDecoration(
      hintText: tx("Masukkan nomor resi", "Enter receipt number"),
      hintStyle: appleStyle(
        color: tertiaryText,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.15,
      ),
      prefixIcon: const Icon(
        Icons.confirmation_number_outlined,
        color: Color(0xFFFF3B30),
      ),
      suffixIcon: hasText
          ? Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _HoverIconButton(
                onTap: _clearTracking,
                isDarkMode: isDarkMode,
                icon: Icons.close_rounded,
                iconColor: secondaryText,
                hoverColor: const Color(0xFFFF3B30),
              ),
            )
          : null,
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.72),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(19),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(19),
        borderSide: BorderSide(
          color: borderColor,
          width: 0.9,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(19),
        borderSide: const BorderSide(
          color: Color(0xFFFF3B30),
          width: 1.2,
        ),
      ),
    );
  }

  Widget _glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    double radius = 26,
    Border? border,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(radius),
            border: border ??
                Border.all(
                  color: borderColor,
                  width: 0.9,
                ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.24)
                    : Colors.black.withOpacity(0.055),
                blurRadius: 30,
                spreadRadius: -16,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: appleStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.45,
        color: primaryText,
      ),
    );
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

  // ✅ Realtime Firestore tracking
  Future<void> _trackShipment({bool isAutoRefresh = false}) async {
    final input = trackingController.text.trim();
    final normalizedInput = input.toUpperCase();

    if (input.isEmpty) {
      if (!isAutoRefresh) {
        _showMessage(
          tx(
            "Nomor resi tidak boleh kosong",
            "Receipt number cannot be empty",
          ),
          isSuccess: false,
        );
      }
      return;
    }

    _stopTrackingRefresh();

    setState(() {
      trackingController.text = normalizedInput;

      if (!isAutoRefresh) {
        trackingNumber = "";
        currentStatusRaw = "";
        currentStatus = "";
        currentLocation = "";
        estimatedTime = "";
        exceptionMessage = "";
        serviceType = "";
        truckDriver = "";
        truckPlate = "";
        truckUnit = "";
        truckPhone = "";
        truckLocationName = "";
        truckGps = "";
        truckDistance = "";
        locationUpdatedAt = "";
        originCity = "";
        destinationCity = "";
        deliveryProgress = 0.0;

        _hasSearched = false;
        _notFound = false;

        timeline = [];
      }

      _isLoading = !isAutoRefresh;
    });

    _shipSub = FirebaseFirestore.instance
        .collection('shipments')
        .where('tracking_number', isEqualTo: normalizedInput)
        .limit(1)
        .snapshots()
        .listen(
      (query) {
        if (!mounted) return;

        if (query.docs.isEmpty) {
          setState(() {
            trackingNumber = normalizedInput;
            currentStatusRaw = "";
            currentStatus = "";
            currentLocation = "";
            estimatedTime = "";
            exceptionMessage = "";
            serviceType = "";
            truckDriver = "";
            truckPlate = "";
            truckUnit = "";
            truckPhone = "";
            truckLocationName = "";
            truckGps = "";
            truckDistance = "";
            locationUpdatedAt = "";
            originCity = "";
            destinationCity = "";
            deliveryProgress = 0.0;
            _hasSearched = true;
            _notFound = true;
            _isLoading = false;
            timeline = [];
          });
          return;
        }

        final doc = query.docs.first;
        final data = doc.data();

        unawaited(
          _autoAdvanceShipmentIfNeeded(
            docRef: doc.reference,
            data: data,
            trackingCode: normalizedInput,
          ),
        );
        _applyShipmentData(data, normalizedInput);
        _listenTrackingLogs(doc.id);
      },
      onError: (_) {
        if (!mounted) return;

        setState(() {
          trackingNumber = normalizedInput;
          currentStatusRaw = "";
          currentStatus = "";
          currentLocation = "";
          estimatedTime = "";
          exceptionMessage = "";
          serviceType = "";
          truckDriver = "";
          truckPlate = "";
          truckUnit = "";
          truckPhone = "";
          truckLocationName = "";
          truckGps = "";
          truckDistance = "";
          locationUpdatedAt = "";
          originCity = "";
          destinationCity = "";
          deliveryProgress = 0.0;
          _hasSearched = true;
          _notFound = true;
          _isLoading = false;
          timeline = [];
        });

        _showMessage(
          tx(
            "Gagal menghubungkan ke server",
            "Failed to connect to server",
          ),
          isSuccess: false,
        );
      },
    );
  }

  void _applyShipmentData(
    Map<String, dynamic> data,
    String normalizedInput,
  ) {
    final statusRaw = data['status']?.toString() ?? '';
    final gpsString = _truckGpsFromData(data);

    setState(() {
      trackingNumber = data['tracking_number']?.toString() ?? normalizedInput;
      currentStatusRaw = statusRaw;
      currentStatus = _statusLabel(statusRaw);
      currentLocation = _translatedBackendText(
        _displayValue(
          data['current_location'] ??
              data['location'] ??
              data['destination_city'],
        ),
      );
      estimatedTime = _displayValue(data['estimated_delivery']);
      serviceType = _displayValue(data['service_type']);
      exceptionMessage = _translatedBackendText(
        _exceptionFromStatus(statusRaw),
      );
      truckDriver = _displayValue(data['truck_driver']);
      truckPlate = _displayValue(data['truck_plate']);
      truckUnit = _displayValue(
        data['truck_unit'] ??
            data['unit_type'] ??
            data['vehicle_type'] ??
            data['truck_type'],
      );
      truckPhone = _displayValue(
        data['truck_phone'] ?? data['driver_phone'],
      );
      truckLocationName = _displayValue(
        data['truck_location_name'] ??
            data['unit_location'] ??
            data['current_location'] ??
            data['location'],
      );
      truckGps = gpsString;
      truckDistance = _translatedDistance(
        _displayValue(data['truck_distance']),
      );
      locationUpdatedAt = _timestampText(data['location_updated_at']);
      originCity = _displayValue(data['origin_city'] ?? data['sender_address']);
      destinationCity = _displayValue(
        data['destination_city'] ?? data['receiver_address'],
      );
      deliveryProgress = _progressFromStatus(statusRaw).clamp(0.0, 1.0);
      _hasSearched = true;
      _notFound = false;
      _isLoading = false;
    });
  }

  void _listenTrackingLogs(String shipmentId) {
    if (_activeLogShipmentId == shipmentId && _logSub != null) return;

    _logSub?.cancel();
    _activeLogShipmentId = shipmentId;

    _logSub = FirebaseFirestore.instance
        .collection('shipments')
        .doc(shipmentId)
        .collection('tracking_logs')
        .orderBy('created_at', descending: false)
        .snapshots()
        .listen((logsSnapshot) {
      if (!mounted) return;

      final rawTimeline = logsSnapshot.docs.map((logDoc) {
        final log = logDoc.data();
        final logStatus = log['status']?.toString() ?? '';

        return {
          'title': _statusLabel(logStatus),
          'title_en': _statusLabel(logStatus),
          'raw_status': logStatus,
          'location': _displayValue(log['location']),
          'time': _timestampText(log['created_at']),
          'done': true,
          'type': _typeFromStatus(logStatus),
        };
      }).toList();

      setState(() {
        timeline = rawTimeline.map((item) {
          return {
            'title': tx(
              item['title']?.toString() ?? '-',
              item['title_en']?.toString() ?? item['title']?.toString() ?? '-',
            ),
            'location': _translatedBackendText(
              _timelineLocationText(
                status: item['raw_status']?.toString() ?? '',
                location: item['location']?.toString() ?? '-',
              ),
            ),
            'time': item['time']?.toString() ?? '-',
            'done': item['done'] == true,
            'icon': _timelineIcon(item['type']?.toString() ?? ''),
          };
        }).toList();
      });
    });
  }

  // ✅ Helper: hitung progress dari status
  double _progressFromStatus(String status) {
    switch (status) {
      case 'Pending':
      case 'Pickup Requested':
      case 'Dropoff Requested':
        return 0.1;
      case 'Dropoff Processed':
      case 'Processing':
        return 0.2;
      case 'Picked Up':
        return 0.35;
      case 'In Transit':
        return 0.55;
      case 'Arrived at Sorting Center':
        return 0.70;
      case 'Out for Delivery':
        return 0.85;
      case 'Delivered':
        return 1.0;
      case 'Cancelled':
        return 0.0;
      default:
        return 0.1;
    }
  }

  // ✅ Helper: tipe timeline dari status
  String _typeFromStatus(String status) {
    switch (status) {
      case 'Pending':
      case 'Pickup Requested':
      case 'Dropoff Requested':
      case 'Dropoff Processed':
      case 'Processing':
        return 'created';
      case 'Picked Up':
        return 'picked_up';
      case 'In Transit':
      case 'Arrived at Sorting Center':
        return 'in_transit';
      case 'Out for Delivery':
        return 'out_for_delivery';
      case 'Delivered':
        return 'delivered';
      default:
        return 'created';
    }
  }

  // ✅ Helper: pesan exception dari status
  String _exceptionFromStatus(String status) {
    switch (status) {
      case 'Delivered':
        return 'Paket sudah sampai tujuan.';
      case 'Cancelled':
        return 'Pengiriman dibatalkan.';
      case 'Delayed':
        return 'Pengiriman mengalami sedikit keterlambatan.';
      default:
        return 'Pengiriman berjalan normal.';
    }
  }

  Widget _buildInfoCard({
    required String label,
    required String value,
    required IconData icon,
    Color? iconColor,
  }) {
    final activeColor = iconColor ?? const Color(0xFF007AFF);

    return _glassCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            height: 47,
            width: 47,
            decoration: BoxDecoration(
              color: activeColor.withOpacity(isDarkMode ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: activeColor.withOpacity(0.11),
              ),
            ),
            child: Icon(
              icon,
              color: activeColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: appleStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w500,
                    color: tertiaryText,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: appleStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                    letterSpacing: -0.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Column(
      children: [
        const SizedBox(height: 20),
        _glassCard(
          radius: 28,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
          child: Column(
            children: [
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Color(0xFFFF3B30),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                tx("Mengecek nomor resi...", "Checking receipt number..."),
                textAlign: TextAlign.center,
                style: appleStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: primaryText,
                  letterSpacing: -0.45,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tx("Mohon tunggu sebentar.", "Please wait a moment."),
                textAlign: TextAlign.center,
                style: appleStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: tertiaryText,
                  letterSpacing: -0.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotFoundCard() {
    return Column(
      children: [
        const SizedBox(height: 20),
        _glassCard(
          radius: 28,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
          border: Border.all(
            color: const Color(0xFFFF3B30).withOpacity(0.30),
            width: 0.9,
          ),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30).withOpacity(
                    isDarkMode ? 0.18 : 0.10,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFF3B30).withOpacity(0.20),
                  ),
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  color: Color(0xFFFF3B30),
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                tx(
                  "Nomor resi tidak ditemukan",
                  "Receipt number not found",
                ),
                textAlign: TextAlign.center,
                style: appleStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.65,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tx(
                  "Pastikan nomor resi sudah benar atau salin dari halaman Order Saya.",
                  "Make sure the receipt number is correct or copy it from My Orders.",
                ),
                textAlign: TextAlign.center,
                style: appleStyle(
                  fontSize: 14,
                  height: 1.38,
                  fontWeight: FontWeight.w500,
                  color: tertiaryText,
                  letterSpacing: -0.12,
                ),
              ),
              if (trackingNumber.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.055)
                        : Colors.white.withOpacity(0.64),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderColor,
                      width: 0.9,
                    ),
                  ),
                  child: Text(
                    trackingNumber,
                    textAlign: TextAlign.center,
                    style: appleStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: primaryText,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOpenStreetMap() {
    final truckPosition = _parseGps(truckGps);
    final accentColor = _serviceColor(serviceType, status: currentStatusRaw);

    if (truckPosition == null) {
      return Container(
        height: 240,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: isDarkMode
              ? Colors.white.withOpacity(0.055)
              : Colors.black.withOpacity(0.045),
          border: Border.all(
            color: borderColor,
            width: 0.9,
          ),
        ),
        child: Text(
          tx(
            "Lokasi unit belum tersedia",
            "Unit location is not available yet",
          ),
          textAlign: TextAlign.center,
          style: appleStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: tertiaryText,
            letterSpacing: -0.15,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 260,
        width: double.infinity,
        child: Stack(
          children: [
            FlutterMap(
              key: ValueKey(truckGps),
              options: MapOptions(
                initialCenter: truckPosition,
                initialZoom: 15,
                minZoom: 4,
                maxZoom: 18,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: "com.example.ajp_access",
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: truckPosition,
                      width: 66,
                      height: 66,
                      child: Container(
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.34),
                              blurRadius: 18,
                              spreadRadius: -4,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.local_shipping_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(
                      "OpenStreetMap contributors",
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.44)
                          : Colors.white.withOpacity(0.80),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.12)
                            : Colors.white.withOpacity(0.75),
                        width: 0.9,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.my_location_rounded,
                          color: accentColor,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _coordinateText(truckPosition),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appleStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: primaryText,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGpsTruckCard() {
    final truckPosition = _parseGps(truckGps);
    final accentColor = _serviceColor(serviceType, status: currentStatusRaw);

    return _glassCard(
      radius: 28,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(tx("Unit Pengiriman", "Delivery Unit")),
          const SizedBox(height: 14),
          _buildOpenStreetMap(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniTruckInfo(
                  label: tx("Sopir", "Driver"),
                  value: truckDriver,
                  icon: Icons.person_rounded,
                  color: const Color(0xFF007AFF),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _miniTruckInfo(
                  label: tx("Kontak", "Contact"),
                  value: truckPhone,
                  icon: Icons.call_rounded,
                  color: const Color(0xFFFF9500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _miniTruckInfo(
                  label: tx("Unit", "Unit"),
                  value: truckUnit,
                  icon: Icons.local_shipping_rounded,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _miniTruckInfo(
                  label: tx("Plat", "Plate"),
                  value: truckPlate,
                  icon: Icons.pin_rounded,
                  color: const Color(0xFF5856D6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _miniTruckInfo(
            label: tx("Lokasi Unit", "Unit Location"),
            value: truckLocationName,
            icon: Icons.location_on_rounded,
            color: const Color(0xFF00A8A8),
          ),
          const SizedBox(height: 10),
          _miniTruckInfo(
            label: tx("Titik Koordinat", "Coordinate Point"),
            value: _coordinateText(truckPosition),
            icon: Icons.gps_fixed_rounded,
            color: const Color(0xFF34C759),
          ),
          const SizedBox(height: 10),
          _miniTruckInfo(
            label: tx("Jarak ke Tujuan", "Distance to Destination"),
            value: truckDistance,
            icon: Icons.route_rounded,
            color: accentColor,
          ),
          if (locationUpdatedAt.isNotEmpty && locationUpdatedAt != "-") ...[
            const SizedBox(height: 10),
            _miniTruckInfo(
              label: tx("Update Terakhir", "Last Updated"),
              value: locationUpdatedAt,
              icon: Icons.update_rounded,
              color: const Color(0xFF5856D6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniTruckInfo({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withOpacity(isDarkMode ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withOpacity(0.16),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: appleStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: tertiaryText,
                    letterSpacing: -0.05,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.trim().isEmpty ? "-" : value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: appleStyle(
                    fontSize: 13.2,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                    letterSpacing: -0.18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required Map<String, dynamic> item,
    required bool isLast,
  }) {
    final isDone = item["done"] == true;
    final icon = item["icon"] as IconData;
    final activeColor = isDone
        ? _serviceColor(serviceType, status: currentStatusRaw)
        : tertiaryText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: activeColor.withOpacity(isDarkMode ? 0.18 : 0.10),
                shape: BoxShape.circle,
                border: Border.all(
                  color: activeColor.withOpacity(0.20),
                ),
              ),
              child: Icon(
                icon,
                color: activeColor,
                size: 18,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 42,
                color: isDarkMode ? Colors.white24 : Colors.black12,
              ),
          ],
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1, bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["title"]?.toString() ?? "-",
                  style: appleStyle(
                    fontSize: 14.7,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item["location"]?.toString() ?? "-",
                  style: appleStyle(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                    letterSpacing: -0.08,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item["time"]?.toString() ?? "-",
                  style: appleStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w500,
                    color: tertiaryText,
                    letterSpacing: -0.05,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingForm() {
    return _glassCard(
      radius: 28,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(tx("Masukkan Nomor Resi", "Enter Receipt Number")),
          const SizedBox(height: 6),
          Text(
            tx(
              "Lacak paket kamu dengan nomor resi atau hasil scan barcode.",
              "Track your package using a receipt number or barcode scan result.",
            ),
            style: appleStyle(
              fontSize: 13.2,
              fontWeight: FontWeight.w500,
              color: tertiaryText,
              height: 1.32,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: trackingController,
            style: fieldTextStyle,
            decoration: _inputDecoration(),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _trackShipment(),
          ),
          const SizedBox(height: 18),
          _hoverScaleButton(
            onTap: _isLoading ? null : () => _trackShipment(),
            child: Container(
              height: 52,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF3B30).withOpacity(0.25),
                    blurRadius: 18,
                    spreadRadius: -8,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.6,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tx("Lacak Sekarang", "Track Now"),
                          style: appleStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.25,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    if (_isLoading) {
      return _buildLoadingCard();
    }

    if (!_hasSearched) {
      return const SizedBox.shrink();
    }

    if (_notFound) {
      return _buildNotFoundCard();
    }

    final accentColor = _serviceColor(serviceType, status: currentStatusRaw);

    return Column(
      children: [
        const SizedBox(height: 20),
        _buildInfoCard(
          label: tx("Nomor Resi", "Receipt Number"),
          value: trackingNumber,
          icon: Icons.confirmation_number_outlined,
          iconColor: accentColor,
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          label: tx("Status Saat Ini", "Current Status"),
          value: currentStatus,
          icon: Icons.local_shipping_outlined,
          iconColor: accentColor,
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          label: tx("Layanan", "Service"),
          value: serviceType,
          icon: Icons.inventory_2_outlined,
          iconColor: accentColor,
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          label: tx("Lokasi Saat Ini", "Current Location"),
          value: currentLocation,
          icon: Icons.location_on_outlined,
          iconColor: const Color(0xFF34C759),
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          label: tx("Estimasi Sampai", "Estimated Arrival"),
          value: estimatedTime,
          icon: Icons.schedule_outlined,
          iconColor: const Color(0xFF5856D6),
        ),
        const SizedBox(height: 20),
        _buildGpsTruckCard(),
        const SizedBox(height: 20),
        _glassCard(
          radius: 24,
          padding: const EdgeInsets.all(16),
          border: Border.all(
            color: Colors.orange.withOpacity(0.35),
            width: 0.9,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx("Catatan Pengiriman", "Shipment Note"),
                      style: appleStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exceptionMessage,
                      style: appleStyle(
                        fontSize: 13.2,
                        fontWeight: FontWeight.w500,
                        color: tertiaryText,
                        height: 1.3,
                        letterSpacing: -0.08,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _glassCard(
          radius: 28,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(tx("Perjalanan Paket", "Shipment Journey")),
              const SizedBox(height: 18),
              ...List.generate(
                timeline.length,
                (index) => _buildTimelineItem(
                  item: timeline[index],
                  isLast: index == timeline.length - 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _clearTracking();
        return true;
      },
      child: Scaffold(
        backgroundColor: pageBackground,
        appBar: AppBar(
          backgroundColor: pageBackground,
          foregroundColor: primaryText,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 10,
          automaticallyImplyLeading: false,
          leadingWidth: 72,
          leading: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Center(
              child: _HoverIconButton(
                onTap: _handleBack,
                isDarkMode: isDarkMode,
                icon: Icons.arrow_back_rounded,
                iconColor: const Color(0xFFFF3B30),
                hoverColor: const Color(0xFFFF3B30),
              ),
            ),
          ),
          title: Text(
            tx("Lacak Resi", "Track Receipt"),
            style: appleStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.55,
              color: primaryText,
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          child: Column(
            children: [
              _buildTrackingForm(),
              _buildResultSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final Duration duration;

  const _HoverScaleButton({
    required this.child,
    required this.onTap,
    this.scale = 0.985,
    this.duration = const Duration(milliseconds: 160),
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
            ? 1.018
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

class _HoverIconButton extends StatefulWidget {
  final VoidCallback? onTap;
  final bool isDarkMode;
  final IconData icon;
  final Color iconColor;
  final Color hoverColor;

  const _HoverIconButton({
    required this.onTap,
    required this.isDarkMode,
    required this.icon,
    required this.iconColor,
    required this.hoverColor,
  });

  @override
  State<_HoverIconButton> createState() => _HoverIconButtonState();
}

class _HoverIconButtonState extends State<_HoverIconButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed
        ? 0.92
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
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: (widget.iconColor == widget.hoverColor || _isHovered)
                  ? widget.hoverColor.withOpacity(
                      widget.isDarkMode ? 0.16 : 0.08,
                    )
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (widget.iconColor == widget.hoverColor || _isHovered)
                    ? widget.hoverColor.withOpacity(
                        widget.isDarkMode ? 0.24 : 0.18,
                      )
                    : Colors.transparent,
                width: 0.9,
              ),
              boxShadow: (widget.iconColor == widget.hoverColor || _isHovered)
                  ? [
                      BoxShadow(
                        color: widget.hoverColor.withOpacity(
                          widget.isDarkMode ? 0.10 : 0.08,
                        ),
                        blurRadius: 16,
                        spreadRadius: -8,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              widget.icon,
              color: _isHovered ? widget.hoverColor : widget.iconColor,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
