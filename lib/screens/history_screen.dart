import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';
import '../services/auth_service.dart';

class HistoryScreen extends StatefulWidget {
  final String Function(String) tr;

  const HistoryScreen({
    super.key,
    required this.tr,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String selectedStatus = "all";
  late Future<List<Map<String, dynamic>>> _shipmentsFuture;

  final Set<String> _ratedTrackingNumbers = {};
  final Map<String, int> _ratings = {};

  final List<Map<String, String>> filters = const [
    {
      "labelKey": "all",
      "value": "all",
    },
    {
      "labelKey": "pending",
      "value": "waiting",
    },
    {
      "labelKey": "inTransit",
      "value": "journey",
    },
    {
      "labelKey": "delivered",
      "value": "delivered",
    },
    {
      "labelKey": "delayed",
      "value": "problem",
    },
  ];

  @override
  void initState() {
    super.initState();
    _shipmentsFuture = _fetchShipments();
    _loadRatedShipments();
  }

  String tr(String key) => widget.tr(key);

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

  String _serviceLabel(String? value) {
    final raw = (value ?? "").trim().toLowerCase();

    switch (raw) {
      case "regular":
      case "reguler":
        return tx("Reguler", "Regular");
      case "express":
      case "ekspres":
        return tx("Ekspres", "Express");
      case "economy":
      case "ekonomi":
      case "hemat":
        return tx("Ekonomi", "Economy");
      case "cargo":
      case "kargo":
        return tx("Kargo", "Cargo");
      default:
        return value == null || value.trim().isEmpty ? "-" : value.trim();
    }
  }

  String _statusGroup(String status) {
    switch (status) {
      case "Pending":
      case "Pickup Requested":
      case "Dropoff Requested":
        return "waiting";

      case "Dropoff Processed":
      case "Processing":
      case "Picked Up":
      case "In Transit":
      case "Arrived at Sorting Center":
      case "Out for Delivery":
        return "journey";

      case "Delivered":
        return "delivered";

      case "Delayed":
      case "Cancelled":
        return "problem";

      default:
        return "waiting";
    }
  }

  bool _matchesSelectedStatus(String status) {
    if (selectedStatus == "all") return true;
    return _statusGroup(status) == selectedStatus;
  }

  DateTime? _dateFromFirestore(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  DateTime? _dateFromText(dynamic value) {
    final text = value?.toString().trim() ?? "";
    if (text.isEmpty || text == "-") return null;
    return DateTime.tryParse(text);
  }

  bool _isFinalStatus(String status) {
    return status == "Delivered" || status == "Cancelled";
  }

  bool _isWaitingForScan(String status) {
    return status == "Pending" ||
        status == "Pickup Requested" ||
        status == "Dropoff Requested";
  }

  int _statusStep(String status) {
    switch (status) {
      case "Pending":
      case "Pickup Requested":
      case "Dropoff Requested":
        return 1;
      case "Dropoff Processed":
      case "Processing":
        return 2;
      case "Picked Up":
        return 3;
      case "In Transit":
        return 4;
      case "Arrived at Sorting Center":
        return 5;
      case "Out for Delivery":
        return 6;
      case "Delivered":
        return 7;
      default:
        return 1;
    }
  }

  String _routeTextForAutoStatus(Map<String, dynamic> data) {
    return [
      data["origin_city"]?.toString() ?? "",
      data["destination_city"]?.toString() ?? "",
      data["origin_province"]?.toString() ?? "",
      data["destination_province"]?.toString() ?? "",
      data["sender_address"]?.toString() ?? "",
      data["receiver_address"]?.toString() ?? "",
    ].join(" ").toLowerCase();
  }

  bool _isJabodetabekRoute(Map<String, dynamic> data) {
    final route = _routeTextForAutoStatus(data);

    final hasJakarta = route.contains("jakarta") || route.contains("dki");
    final hasBekasi = route.contains("bekasi");
    final hasBogor = route.contains("bogor");
    final hasDepok = route.contains("depok");
    final hasTangerang = route.contains("tangerang");

    return hasJakarta &&
        (hasBekasi || hasBogor || hasDepok || hasTangerang);
  }

  int _effectiveLeadTimeDays(Map<String, dynamic> data) {
    if (_isJabodetabekRoute(data)) return 1;

    final rawLeadTime = data["lead_time_days"];
    if (rawLeadTime is int && rawLeadTime > 0) return rawLeadTime;

    final parsedLeadTime = int.tryParse(rawLeadTime?.toString() ?? "");
    if (parsedLeadTime != null && parsedLeadTime > 0) return parsedLeadTime;

    final createdAt = _dateFromFirestore(data["created_at"]);
    final estimatedDelivery = _dateFromText(data["estimated_delivery"]);

    if (createdAt != null && estimatedDelivery != null) {
      final diff = estimatedDelivery.difference(createdAt).inDays;
      if (diff > 0) return diff;
    }

    return 3;
  }

  String _targetAutoStatus(Map<String, dynamic> data) {
    final currentStatus = data["status"]?.toString() ?? "";
    if (_isFinalStatus(currentStatus)) return currentStatus;
    if (_isWaitingForScan(currentStatus)) return currentStatus;

    final baseTime = _dateFromFirestore(data["scanned_at"]) ??
        _dateFromFirestore(data["receipt_issued_at"]) ??
        _dateFromFirestore(data["updated_at"]) ??
        _dateFromFirestore(data["created_at"]);
    if (baseTime == null) return currentStatus;

    final elapsed = DateTime.now().difference(baseTime);
    final leadTimeDays = _effectiveLeadTimeDays(data);

    if (elapsed.inHours >= leadTimeDays * 24) {
      return "Delivered";
    }
    if (elapsed.inHours >= 3) {
      return "In Transit";
    }
    if (elapsed.inHours >= 2) {
      return "Picked Up";
    }

    return currentStatus;
  }

  DateTime? _shipmentStartTime(Map<String, dynamic> data) {
    return _dateFromFirestore(data["scanned_at"]) ??
        _dateFromFirestore(data["receipt_issued_at"]) ??
        _dateFromFirestore(data["updated_at"]);
  }

  String? _autoEstimatedDeliveryText(Map<String, dynamic> data) {
    final createdAt = _shipmentStartTime(data) ??
        _dateFromFirestore(data["created_at"]);
    if (createdAt == null) return null;

    final date = createdAt.add(
      Duration(days: _effectiveLeadTimeDays(data)),
    );

    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<Map<String, dynamic>> _autoAdvanceShipmentIfNeeded(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    try {
      final data = Map<String, dynamic>.from(doc.data());
      data["id"] = doc.id;

      final currentStatus = data["status"]?.toString() ?? "";
      final targetStatus = _targetAutoStatus(data);

      if (targetStatus.isEmpty ||
          targetStatus == currentStatus ||
          _statusStep(targetStatus) <= _statusStep(currentStatus)) {
        return data;
      }

      final destination = _safeText(data["destination_city"]);
      final leadTimeDays = _effectiveLeadTimeDays(data);
      final correctedEstimatedDelivery = _autoEstimatedDeliveryText(data);

      final displayData = Map<String, dynamic>.from(data);
      displayData["status"] = targetStatus;
      displayData["lead_time_days"] = leadTimeDays;
      if (correctedEstimatedDelivery != null) {
        displayData["estimated_delivery"] = correctedEstimatedDelivery;
      }

      final update = <String, dynamic>{
        "status": targetStatus,
        "lead_time_days": leadTimeDays,
        "updated_at": FieldValue.serverTimestamp(),
      };

      if (correctedEstimatedDelivery != null) {
        update["estimated_delivery"] = correctedEstimatedDelivery;
      }

      String logLocation = destination;
      String logDescription = "Status pengiriman diperbarui otomatis.";

      if (targetStatus == "Picked Up") {
        update["auto_picked_up"] = true;
        logLocation = _safeText(data["origin_city"]);
        logDescription = "Paket sudah diterima oleh unit pengiriman.";
      } else if (targetStatus == "In Transit") {
        update["auto_in_transit"] = true;
        update["current_location"] = "Dalam perjalanan menuju $destination";
        logLocation = _safeText(data["origin_city"]);
        logDescription = "Paket sedang dalam perjalanan menuju kota tujuan.";
      } else if (targetStatus == "Delivered") {
        update["auto_delivered"] = true;
        update["delivered_at"] = FieldValue.serverTimestamp();
        update["current_location"] = destination;
        update["truck_distance"] = "Paket sudah sampai tujuan";
        logLocation = destination;
        logDescription = "Paket sudah sampai tujuan.";
        displayData["current_location"] = destination;
        displayData["truck_distance"] = "Paket sudah sampai tujuan";
      }

      try {
        await doc.reference.update(update);

        await doc.reference.collection("tracking_logs").add({
          "status": targetStatus,
          "location": logLocation,
          "description": logDescription,
          "created_at": FieldValue.serverTimestamp(),
        });
      } catch (_) {
        // Kalau rules menolak update, data tetap ditampilkan dengan status lokal.
      }

      return displayData;
    } catch (_) {
      final fallback = Map<String, dynamic>.from(doc.data());
      fallback["id"] = doc.id;
      return fallback;
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _loadShipmentSnapshot(
    String userId,
  ) async {
    try {
      return await FirebaseFirestore.instance
          .collection('shipments')
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();
    } catch (_) {
      return FirebaseFirestore.instance
          .collection('shipments')
          .where('user_id', isEqualTo: userId)
          .get();
    }
  }

  Future<List<Map<String, dynamic>>> _fetchShipments() async {
    final userId = AuthService.currentUserId;
    if (userId == null) throw Exception("User belum login");

    final snapshot = await _loadShipmentSnapshot(userId);

    final shipments = <Map<String, dynamic>>[];
    for (final doc in snapshot.docs) {
      final item = await _autoAdvanceShipmentIfNeeded(doc);
      shipments.add(item);
    }

    shipments.sort((a, b) {
      final aDate = _dateFromFirestore(a["created_at"]) ?? DateTime(1970);
      final bDate = _dateFromFirestore(b["created_at"]) ?? DateTime(1970);
      return bDate.compareTo(aDate);
    });

    return shipments.where((item) {
      final status = item["status"]?.toString() ?? "";
      return _matchesSelectedStatus(status);
    }).toList();
  }

  Future<void> _loadRatedShipments() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList("rated_tracking_numbers") ?? [];

    final loadedRatings = <String, int>{};

    for (final trackingNumber in saved) {
      loadedRatings[trackingNumber] =
          prefs.getInt("rating_$trackingNumber") ?? 0;
    }

    if (!mounted) return;

    setState(() {
      _ratedTrackingNumbers
        ..clear()
        ..addAll(saved);

      _ratings
        ..clear()
        ..addAll(loadedRatings);
    });
  }

  Future<void> _saveRatedShipment(String trackingNumber, int rating) async {
    final prefs = await SharedPreferences.getInstance();

    _ratedTrackingNumbers.add(trackingNumber);
    _ratings[trackingNumber] = rating;

    await prefs.setStringList(
      "rated_tracking_numbers",
      _ratedTrackingNumbers.toList(),
    );

    await prefs.setInt("rating_$trackingNumber", rating);

    if (!mounted) return;

    setState(() {});

    _showMessage(
      tx(
        "Terima kasih, rating berhasil disimpan",
        "Thank you, rating saved successfully",
      ),
    );
  }

  void _changeFilter(String status) {
    setState(() {
      selectedStatus = status;
      _shipmentsFuture = _fetchShipments();
    });
  }

  void _showMessage(String message, {bool isSuccess = true}) {
    AppNotification.show(
      context,
      message: message,
      isSuccess: isSuccess,
    );
  }

  Future<void> _copyTrackingNumber(String trackingNumber) async {
    if (trackingNumber.trim().isEmpty || trackingNumber == "-") return;

    await Clipboard.setData(
      ClipboardData(text: trackingNumber),
    );

    if (!mounted) return;

    _showMessage(
      tx(
        "Nomor resi berhasil disalin",
        "Tracking number copied successfully",
      ),
    );
  }

  Future<void> _cancelShipment({
    required String trackingNumber,
    required String reason,
  }) async {
    final userId = AuthService.currentUserId;

    if (userId == null) {
      _showMessage(
        tx("User belum login", "User is not logged in"),
        isSuccess: false,
      );
      return;
    }

    try {
      final query = await FirebaseFirestore.instance
          .collection('shipments')
          .where('tracking_number', isEqualTo: trackingNumber)
          .where('user_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        if (!mounted) return;
        _showMessage(
          tx("Order tidak ditemukan", "Order not found"),
          isSuccess: false,
        );
        return;
      }

      final docId = query.docs.first.id;
      final currentStatus = query.docs.first.data()['status'];

      if (!_canCancelShipment(currentStatus)) {
        if (!mounted) return;
        _showMessage(
          tx("Order tidak bisa dibatalkan", "Order cannot be cancelled"),
          isSuccess: false,
        );
        return;
      }

      await FirebaseFirestore.instance
          .collection('shipments')
          .doc(docId)
          .update({
        'status': 'Cancelled',
        'updated_at': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('shipments')
          .doc(docId)
          .collection('tracking_logs')
          .add({
        'status': 'Cancelled',
        'location': '-',
        'description': reason,
        'created_at': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _showMessage(
        tx("Order berhasil dibatalkan", "Order cancelled successfully"),
      );

      setState(() {
        selectedStatus = "all";
        _shipmentsFuture = _fetchShipments();
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        tx("Gagal membatalkan order", "Failed to cancel order"),
        isSuccess: false,
      );
    }
  }

  Future<void> _scanShipment({
    required String trackingNumber,
  }) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('shipments')
          .where('tracking_number', isEqualTo: trackingNumber)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        if (!mounted) return;
        _showMessage(
          tx("Order tidak ditemukan", "Order not found"),
          isSuccess: false,
        );
        return;
      }

      final doc = query.docs.first;
      final docId = doc.id;
      final data = doc.data();
      final currentStatus = data['status']?.toString() ?? "";
      final shipmentMethod = data['shipment_method']?.toString() ?? "";
      final nextStatus = _statusAfterBarcodeScan(
        currentStatus,
        shipmentMethod: shipmentMethod,
      );
      final originCity = _safeText(data['origin_city']);
      final logDescription = nextStatus == "Picked Up"
          ? "Paket pickup sudah diproses dan diterima kurir."
          : "Paket dropoff sudah diproses di drop point.";

      await FirebaseFirestore.instance
          .collection('shipments')
          .doc(docId)
          .update({
        'status': nextStatus,
        'receipt_issued_at': FieldValue.serverTimestamp(),
        'scanned_at': FieldValue.serverTimestamp(),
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

      if (!mounted) return;

      _showMessage(
        tx(
          "Barcode berhasil discan, resi sudah aktif",
          "Barcode scanned, receipt is now active",
        ),
      );

      setState(() {
        selectedStatus = "journey";
        _shipmentsFuture = _fetchShipments();
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        tx(
          "Gagal menghubungkan ke server",
          "Failed to connect to server",
        ),
        isSuccess: false,
      );
    }
  }

  bool _canRateShipment({
    required String trackingNumber,
    required String status,
  }) {
    final alreadyRated = _ratedTrackingNumbers.contains(trackingNumber);
    final isDelivered = status == "Delivered";
    return isDelivered && !alreadyRated;
  }

  bool _canCancelShipment(String status) {
    return status == "Pending" ||
        status == "Pickup Requested" ||
        status == "Dropoff Requested";
  }

  bool _canShowReceiptNumber(String status) {
    return status == "Dropoff Processed" ||
        status == "Processing" ||
        status == "Picked Up" ||
        status == "In Transit" ||
        status == "Arrived at Sorting Center" ||
        status == "Out for Delivery" ||
        status == "Delivered" ||
        status == "Delayed";
  }

  String _hiddenReceiptTitle(String status) {
    if (status == "Cancelled") {
      return tx("Order dibatalkan", "Order cancelled");
    }
    return tx("Resi belum diterbitkan", "Receipt not issued yet");
  }

  String _hiddenReceiptMessage(String status) {
    if (status == "Processing") {
      return tx(
        "Barcode sudah discan dan resi sudah aktif.",
        "Barcode has been scanned and the receipt is active.",
      );
    }
    if (status == "Cancelled") {
      return tx(
        "Order dibatalkan sebelum resi diterbitkan.",
        "Order was cancelled before the receipt was issued.",
      );
    }
    return tx(
      "Resi akan muncul setelah order diproses admin.",
      "Receipt will appear after the order is processed by admin.",
    );
  }

  String _statusAfterBarcodeScan(
    String currentStatus, {
    String shipmentMethod = "",
  }) {
    if (currentStatus == "Pickup Requested") return "Picked Up";
    if (currentStatus == "Dropoff Requested") return "Dropoff Processed";
    if (shipmentMethod.toLowerCase() == "pickup") return "Picked Up";
    return "Dropoff Processed";
  }

  void _showRatingDialog(String trackingNumber) {
    int selectedRating = 5;

    showDialog(
      context: context,
      barrierColor: isDarkMode
          ? Colors.black.withOpacity(0.62)
          : const Color(0xFF1D1D1F).withOpacity(0.38),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.105)
                              : const Color(0xFFF8F5F6).withOpacity(0.84),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isDarkMode
                                ? Colors.white.withOpacity(0.16)
                                : Colors.white.withOpacity(0.88),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(
                                isDarkMode ? 0.34 : 0.16,
                              ),
                              blurRadius: 36,
                              spreadRadius: -14,
                              offset: const Offset(0, 22),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFF9500).withOpacity(
                                  isDarkMode ? 0.18 : 0.12,
                                ),
                                border: Border.all(
                                  color: const Color(0xFFFF9500)
                                      .withOpacity(0.20),
                                ),
                              ),
                              child: const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFF9500),
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              tx(
                                "Beri Rating Pengiriman",
                                "Rate Your Shipment",
                              ),
                              textAlign: TextAlign.center,
                              style: AppFonts.style(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                color: primaryText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              trackingNumber,
                              textAlign: TextAlign.center,
                              style: AppFonts.style(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: secondaryText,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (index) {
                                final starValue = index + 1;
                                final isSelected =
                                    starValue <= selectedRating;

                                return _hoverScaleButton(
                                  onTap: () {
                                    setDialogState(() {
                                      selectedRating = starValue;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    child: Icon(
                                      isSelected
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: const Color(0xFFFF9500),
                                      size: 38,
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: _hoverScaleButton(
                                    onTap: () => Navigator.pop(dialogContext),
                                    child: Container(
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isDarkMode
                                            ? Colors.white.withOpacity(0.075)
                                            : Colors.white.withOpacity(0.48),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: isDarkMode
                                              ? Colors.white.withOpacity(0.10)
                                              : Colors.white.withOpacity(0.60),
                                          width: 0.9,
                                        ),
                                      ),
                                      child: Text(
                                        tx("Batal", "Cancel"),
                                        style: AppFonts.style(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: primaryText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _hoverScaleButton(
                                    onTap: () async {
                                      Navigator.pop(dialogContext);
                                      await _saveRatedShipment(
                                        trackingNumber,
                                        selectedRating,
                                      );
                                    },
                                    child: Container(
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF3B30),
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFF3B30)
                                                .withOpacity(0.24),
                                            blurRadius: 18,
                                            spreadRadius: -8,
                                            offset: const Offset(0, 9),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        tx("Simpan", "Save"),
                                        style: AppFonts.style(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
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
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Map<String, dynamic>> _trackingTimeline(String status) {
    final steps = [
      {
        "status": "Pending",
        "title": tx("Order dibuat", "Order created"),
        "desc": tx(
          "Order menunggu barcode ditunjukkan ke CS/admin.",
          "Order is waiting for barcode scanning by CS/admin.",
        ),
        "icon": Icons.receipt_long_rounded,
      },
      {
        "status": "Dropoff Processed",
        "title": tx("Dropoff Diproses", "Dropoff processed"),
        "desc": tx(
          "Barcode sudah discan dan resi sudah aktif.",
          "Barcode has been scanned and the receipt is active.",
        ),
        "icon": Icons.qr_code_scanner_rounded,
      },
      {
        "status": "Picked Up",
        "title": tx("Paket diterima", "Package accepted"),
        "desc": tx(
          "Paket sudah diterima oleh kurir atau drop point.",
          "The package has been received by courier or drop point.",
        ),
        "icon": Icons.inventory_2_rounded,
      },
      {
        "status": "In Transit",
        "title": tx("Dalam perjalanan", "In transit"),
        "desc": tx(
          "Paket sedang menuju kota tujuan.",
          "The package is on the way to the destination city.",
        ),
        "icon": Icons.local_shipping_rounded,
      },
      {
        "status": "Arrived at Sorting Center",
        "title": tx("Tiba di gudang sortir", "Arrived at sorting center"),
        "desc": tx(
          "Paket sedang diproses di pusat sortir.",
          "The package is being processed at the sorting center.",
        ),
        "icon": Icons.warehouse_rounded,
      },
      {
        "status": "Out for Delivery",
        "title": tx("Dalam pengantaran", "Out for delivery"),
        "desc": tx(
          "Paket dibawa kurir menuju alamat penerima.",
          "The package is with courier to the recipient address.",
        ),
        "icon": Icons.delivery_dining_rounded,
      },
      {
        "status": "Delivered",
        "title": tx("Terkirim", "Delivered"),
        "desc": tx(
          "Paket sudah diterima di alamat tujuan.",
          "The package has been delivered to the destination address.",
        ),
        "icon": Icons.check_circle_rounded,
      },
    ];

    if (status == "Cancelled") {
      return [
        steps[0],
        {
          "status": "Cancelled",
          "title": tx("Dibatalkan", "Cancelled"),
          "desc": tx(
            "Order dibatalkan sebelum diproses admin.",
            "Order was cancelled before admin processing.",
          ),
          "icon": Icons.cancel_rounded,
        },
      ];
    }

    if (status == "Delayed") {
      return [
        steps[0],
        steps[1],
        steps[2],
        steps[3],
        {
          "status": "Delayed",
          "title": tx("Tertunda", "Delayed"),
          "desc": tx(
            "Pengiriman mengalami keterlambatan sementara.",
            "The shipment is temporarily delayed.",
          ),
          "icon": Icons.warning_rounded,
        },
      ];
    }

    return steps;
  }

  int _currentTimelineIndex(String status) {
    switch (status) {
      case "Pending":
      case "Pickup Requested":
      case "Dropoff Requested":
        return 0;
      case "Dropoff Processed":
      case "Processing":
        return 1;
      case "Picked Up":
        return 2;
      case "In Transit":
        return 3;
      case "Arrived at Sorting Center":
        return 4;
      case "Out for Delivery":
        return 5;
      case "Delivered":
        return 6;
      case "Delayed":
      case "Cancelled":
        return 99;
      default:
        return 0;
    }
  }

  String _statusSummaryTitle(String status, String trackingNumber) {
    if (!_canShowReceiptNumber(status)) {
      return _hiddenReceiptTitle(status);
    }
    return trackingNumber;
  }

  String _safeText(dynamic value, {String fallback = "-"}) {
    if (value is Timestamp) return _formatDateTime(value.toDate());
    if (value is DateTime) return _formatDateTime(value);
    final text = value?.toString().trim() ?? "";
    if (text.isEmpty || text.toLowerCase() == "null") return fallback;
    return text;
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return "$year-$month-$day $hour:$minute";
  }

  String _firstText(
    Map<String, dynamic> item,
    List<String> keys, {
    String fallback = "-",
  }) {
    for (final key in keys) {
      final rawValue = item[key];
      if (rawValue is Timestamp) return _formatDateTime(rawValue.toDate());
      if (rawValue is DateTime) return _formatDateTime(rawValue);

      final value = rawValue?.toString().trim() ?? "";
      if (value.isNotEmpty && value.toLowerCase() != "null") {
        return value;
      }
    }
    return fallback;
  }

  String _addressText(
    Map<String, dynamic> item,
    List<String> keys,
    String city,
  ) {
    final address = _firstText(item, keys, fallback: "");
    if (address.isEmpty || address == "-") {
      return city;
    }
    return address;
  }

  String _moneyText(dynamic value) {
    final raw = value?.toString() ?? "";
    final number = double.tryParse(raw) ?? 0;

    if (number <= 0) return "-";

    final fixed = number.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < fixed.length; i++) {
      final reverseIndex = fixed.length - i;
      buffer.write(fixed[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(".");
      }
    }

    return "Rp ${buffer.toString()}";
  }

  Color _serviceColor(String serviceType, {String status = ""}) {
    final service = serviceType.toLowerCase();

    if (status == "Cancelled") return const Color(0xFF1D1D1F);
    if (status == "Delayed") return const Color(0xFFFF9500);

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

    return _statusColor(status);
  }

  void _showOrderDetailDialog(Map<String, dynamic> item) {
    int selectedTab = 0;

    final trackingNumber = _safeText(item["tracking_number"]);
    final originCity = _safeText(item["origin_city"]);
    final destinationCity = _safeText(item["destination_city"]);
    final status = _safeText(item["status"]);
    final serviceType = _safeText(item["service_type"]);
    final statusColor = _serviceColor(serviceType, status: status);

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: isDarkMode
          ? Colors.black.withOpacity(0.62)
          : const Color(0xFF1D1D1F).withOpacity(0.38),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.105)
                              : const Color(0xFFF8F5F6).withOpacity(0.90),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: isDarkMode
                                ? Colors.white.withOpacity(0.16)
                                : Colors.white.withOpacity(0.90),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(
                                isDarkMode ? 0.34 : 0.16,
                              ),
                              blurRadius: 36,
                              spreadRadius: -14,
                              offset: const Offset(0, 22),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      tx("Order Detail", "Order Detail"),
                                      style: AppFonts.style(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.6,
                                        color: primaryText,
                                      ),
                                    ),
                                  ),
                                  _hoverScaleButton(
                                    onTap: () => Navigator.pop(dialogContext),
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: isDarkMode
                                            ? Colors.white.withOpacity(0.07)
                                            : Colors.white.withOpacity(0.62),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isDarkMode
                                              ? Colors.white.withOpacity(0.10)
                                              : Colors.white.withOpacity(0.70),
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.close_rounded,
                                        color: secondaryText,
                                        size: 21,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: isDarkMode
                                      ? Colors.white.withOpacity(0.065)
                                      : Colors.white.withOpacity(0.72),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: isDarkMode
                                        ? Colors.white.withOpacity(0.08)
                                        : Colors.white.withOpacity(0.80),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        originCity,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.style(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          color: primaryText,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Icon(
                                        Icons.arrow_forward_rounded,
                                        color: statusColor,
                                        size: 30,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        destinationCity,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.style(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          color: primaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: isDarkMode
                                      ? Colors.white.withOpacity(0.06)
                                      : Colors.white.withOpacity(0.62),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isDarkMode
                                        ? Colors.white.withOpacity(0.08)
                                        : Colors.white.withOpacity(0.76),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _detailTabButton(
                                        label: tx("Detail", "Detail"),
                                        selected: selectedTab == 0,
                                        accentColor: statusColor,
                                        onTap: () {
                                          setDialogState(() {
                                            selectedTab = 0;
                                          });
                                        },
                                      ),
                                    ),
                                    Expanded(
                                      child: _detailTabButton(
                                        label: tx("Track", "Track"),
                                        selected: selectedTab == 1,
                                        accentColor: statusColor,
                                        onTap: () {
                                          setDialogState(() {
                                            selectedTab = 1;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(
                                    isDarkMode ? 0.18 : 0.11,
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: statusColor.withOpacity(0.18),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      status == "Delivered"
                                          ? Icons.check_circle_rounded
                                          : status == "Cancelled"
                                              ? Icons.cancel_rounded
                                              : status == "Delayed"
                                                  ? Icons.warning_rounded
                                                  : Icons.local_shipping_rounded,
                                      color: statusColor,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _statusSummaryTitle(
                                          status,
                                          trackingNumber,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.style(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w900,
                                          color: primaryText,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      _statusLabel(status),
                                      style: AppFonts.style(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              selectedTab == 0
                                  ? _buildOrderDetailTab(
                                      item,
                                      dialogContext,
                                    )
                                  : _buildOrderTrackTab(item),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailTabButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? accentColor,
  }) {
    final activeColor = accentColor ?? const Color(0xFFFF3B30);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? isDarkMode
                    ? Colors.white.withOpacity(0.12)
                    : Colors.white.withOpacity(0.95)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? activeColor.withOpacity(0.42)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: AppFonts.style(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: selected ? primaryText : secondaryText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderDetailTab(
    Map<String, dynamic> item,
    BuildContext dialogContext,
  ) {
    final trackingNumber = _safeText(item["tracking_number"]);
    final status = _safeText(item["status"]);
    final canCancel = _canCancelShipment(status);
    final showReceiptNumber = _canShowReceiptNumber(status);

    final originCity = _firstText(
      item,
      ["origin_city", "originCity", "sender_city", "origin"],
      fallback: "-",
    );
    final destinationCity = _firstText(
      item,
      ["destination_city", "destinationCity", "receiver_city", "destination"],
      fallback: "-",
    );

    final senderName = _firstText(
      item,
      ["sender_name", "senderName"],
      fallback: tx("Belum tersedia", "Not available"),
    );
    final senderPhone = _firstText(
      item,
      ["sender_phone", "senderPhone"],
      fallback: tx("Belum tersedia", "Not available"),
    );
    final senderAddress = _addressText(
      item,
      ["sender_address", "senderAddress", "origin_address", "origin"],
      originCity,
    );

    final receiverName = _firstText(
      item,
      ["receiver_name", "receiverName"],
      fallback: tx("Belum tersedia", "Not available"),
    );
    final receiverPhone = _firstText(
      item,
      ["receiver_phone", "receiverPhone"],
      fallback: tx("Belum tersedia", "Not available"),
    );
    final receiverAddress = _addressText(
      item,
      ["receiver_address", "receiverAddress", "destination_address", "destination"],
      destinationCity,
    );

    final createdAt = _firstText(
      item,
      ["created_at", "createdAt", "order_time", "orderTime"],
      fallback: tx("Belum tersedia", "Not available"),
    );

    final packageType = _firstText(
      item,
      ["package_type", "packageType"],
      fallback: "Goods",
    );
    final notes = _firstText(
      item,
      ["package_description", "packageDescription", "notes"],
      fallback: tx("Tidak ada catatan", "No notes"),
    );

    return Column(
      key: const ValueKey<String>("detail-tab"),
      children: [
        _detailInfoCard(
          children: [
            if (showReceiptNumber)
              _detailRow(
                tx("Nomor Resi", "Tracking Number"),
                trackingNumber,
                copyValue: trackingNumber,
              )
            else
              _detailRow(
                tx("Status Resi", "Receipt Status"),
                _hiddenReceiptMessage(status),
              ),
            _detailRow(tx("Status", "Status"), _statusLabel(status)),
            _detailRow(tx("Layanan", "Service"), _safeText(item["service_type"])),
            _detailRow(tx("Waktu Order", "Order Time"), createdAt),
            _detailRow(tx("Estimasi", "Estimate"), _safeText(item["estimated_delivery"])),
            _detailRow(
              tx("Ongkir", "Shipping Fee"),
              _moneyText(item["shipping_cost"] ?? item["total_price"] ?? item["totalPrice"]),
              isLast: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _detailInfoCard(
          children: [
            _detailRow(tx("Kota Asal", "Origin City"), originCity),
            _detailRow(tx("Kota Tujuan", "Destination City"), destinationCity),
            _detailRow(tx("Pengirim", "Sender"), senderName),
            _detailRow(tx("No. Pengirim", "Sender Phone"), senderPhone),
            _detailRow(tx("Alamat Pengirim", "Sender Address"), senderAddress),
            _detailRow(tx("Penerima", "Recipient"), receiverName),
            _detailRow(tx("No. Penerima", "Recipient Phone"), receiverPhone),
            _detailRow(tx("Alamat Penerima", "Recipient Address"), receiverAddress, isLast: true),
          ],
        ),
        const SizedBox(height: 12),
        _detailInfoCard(
          children: [
            _detailRow(tx("Berat", "Weight"), "${_safeText(item["weight"], fallback: "0")} KG"),
            _detailRow(tx("Tipe Paket", "Package Type"), packageType),
            _detailRow(tx("Catatan", "Notes"), notes, isLast: true),
          ],
        ),
        if (canCancel) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _detailActionButton(
                  label: tx("Tampilkan Barcode", "Show Barcode"),
                  icon: Icons.qr_code_2_rounded,
                  color: const Color(0xFF007AFF),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _showBarcodeDialog(item);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _detailActionButton(
                  label: tx("Batalkan", "Cancel"),
                  icon: Icons.close_rounded,
                  color: const Color(0xFFFF3B30),
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _showCancelDialog(trackingNumber);
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildOrderTrackTab(Map<String, dynamic> item) {
    final status = _safeText(item["status"]);
    final serviceType = _safeText(item["service_type"]);
    final serviceColor = _serviceColor(serviceType, status: status);
    final timeline = _trackingTimeline(status);
    final activeIndex = _currentTimelineIndex(status);

    return _detailInfoCard(
      key: const ValueKey<String>("track-tab"),
      children: List.generate(timeline.length, (index) {
        final step = timeline[index];
        final stepStatus = step["status"] as String;
        final isProblemStep =
            stepStatus == "Delayed" || stepStatus == "Cancelled";
        final isDone = activeIndex == 99
            ? index == timeline.length - 1 || index == 0
            : index <= activeIndex;
        final color = isProblemStep
            ? _statusColor(stepStatus)
            : isDone
                ? serviceColor
                : secondaryText.withOpacity(0.42);

        return _timelineRow(
          icon: step["icon"] as IconData,
          title: step["title"] as String,
          desc: step["desc"] as String,
          color: color,
          isLast: index == timeline.length - 1,
        );
      }),
    );
  }

  Widget _detailInfoCard({Key? key, required List<Widget> children}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.060)
            : Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.82),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _detailRow(String label, String value, {bool isLast = false, String? copyValue}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppFonts.style(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: secondaryText,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: AppFonts.style(
                      fontSize: 13.8,
                      height: 1.28,
                      fontWeight: FontWeight.w800,
                      color: primaryText,
                    ),
                  ),
                ),
                if (copyValue != null) ...[
                  const SizedBox(width: 7),
                  _hoverScaleButton(
                    onTap: () => _copyTrackingNumber(copyValue),
                    child: const Icon(Icons.copy_rounded, color: Color(0xFF007AFF), size: 16),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.18),
                blurRadius: 14,
                spreadRadius: -8,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(
                    fontSize: 12.8,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timelineRow({
    required IconData icon,
    required String title,
    required String desc,
    required Color color,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withOpacity(isDarkMode ? 0.20 : 0.13),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.24)),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            if (!isLast)
              Container(width: 1, height: 38, color: color.withOpacity(0.20)),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.style(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: AppFonts.style(
                    fontSize: 12.8,
                    height: 1.30,
                    fontWeight: FontWeight.w600,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showWaitingOrderOptions(Map<String, dynamic> item) {
    final trackingNumber = item["tracking_number"]?.toString() ?? "-";
    final originCity = item["origin_city"]?.toString() ?? "-";
    final destinationCity = item["destination_city"]?.toString() ?? "-";
    final serviceType = _serviceLabel(item["service_type"]?.toString());
    final status = item["status"]?.toString() ?? "-";

    showDialog(
      context: context,
      barrierColor: isDarkMode
          ? Colors.black.withOpacity(0.62)
          : const Color(0xFF1D1D1F).withOpacity(0.38),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.105)
                          : const Color(0xFFF8F5F6).withOpacity(0.88),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withOpacity(0.16)
                            : Colors.white.withOpacity(0.88),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDarkMode ? 0.34 : 0.16),
                          blurRadius: 36,
                          spreadRadius: -14,
                          offset: const Offset(0, 22),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF007AFF).withOpacity(isDarkMode ? 0.18 : 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF007AFF).withOpacity(0.20)),
                          ),
                          child: const Icon(Icons.pending_actions_rounded, color: Color(0xFF007AFF), size: 31),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tx("Order Menunggu", "Waiting Order"),
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          "$originCity → $destinationCity • $serviceType",
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 13.5, fontWeight: FontWeight.w700, color: secondaryText),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _hiddenReceiptMessage(status),
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.15, color: secondaryText),
                        ),
                        const SizedBox(height: 18),
                        _waitingOptionTile(
                          icon: Icons.qr_code_2_rounded,
                          title: tx("Tampilkan barcode ke CS", "Show barcode to CS"),
                          subtitle: tx(
                            "Barcode bisa dibuka kapan saja selama order masih menunggu.",
                            "Barcode can be opened anytime while the order is waiting.",
                          ),
                          color: const Color(0xFF007AFF),
                          onTap: () {
                            Navigator.pop(dialogContext);
                            _showBarcodeDialog(item);
                          },
                        ),
                        const SizedBox(height: 10),
                        _waitingOptionTile(
                          icon: Icons.close_rounded,
                          title: tx("Batalkan order", "Cancel order"),
                          subtitle: tx(
                            "Gunakan jika alamat, nomor HP, berat, atau layanan salah.",
                            "Use this if address, phone number, weight, or service is wrong.",
                          ),
                          color: const Color(0xFFFF3B30),
                          onTap: () {
                            Navigator.pop(dialogContext);
                            _showCancelDialog(trackingNumber);
                          },
                        ),
                        const SizedBox(height: 16),
                        _hoverScaleButton(
                          onTap: () => Navigator.pop(dialogContext),
                          child: Container(
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.50),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                                width: 0.9,
                              ),
                            ),
                            child: Text(tx("Tutup", "Close"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _waitingOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return _hoverScaleButton(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(isDarkMode ? 0.16 : 0.09),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(isDarkMode ? 0.22 : 0.14), width: 0.9),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withOpacity(isDarkMode ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppFonts.style(fontSize: 14.5, fontWeight: FontWeight.w900, letterSpacing: -0.15, color: primaryText)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppFonts.style(fontSize: 12.5, height: 1.28, fontWeight: FontWeight.w600, color: secondaryText)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: color, size: 23),
          ],
        ),
      ),
    );
  }

  void _showBarcodeDialog(Map<String, dynamic> item) {
    final trackingNumber = item["tracking_number"]?.toString() ?? "-";
    final originCity = item["origin_city"]?.toString() ?? "-";
    final destinationCity = item["destination_city"]?.toString() ?? "-";

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: isDarkMode
          ? Colors.black.withOpacity(0.62)
          : const Color(0xFF1D1D1F).withOpacity(0.38),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.105)
                          : const Color(0xFFF8F5F6).withOpacity(0.88),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDarkMode ? Colors.white.withOpacity(0.16) : Colors.white.withOpacity(0.88),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDarkMode ? 0.34 : 0.16),
                          blurRadius: 36,
                          spreadRadius: -14,
                          offset: const Offset(0, 22),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF007AFF).withOpacity(isDarkMode ? 0.18 : 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF007AFF).withOpacity(0.20)),
                          ),
                          child: const Icon(Icons.qr_code_2_rounded, color: Color(0xFF007AFF), size: 31),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tx("Barcode Order", "Order Barcode"),
                          style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          "$originCity → $destinationCity",
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 13.5, fontWeight: FontWeight.w700, color: secondaryText),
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
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 18, spreadRadius: -10, offset: const Offset(0, 10)),
                            ],
                          ),
                          child: Column(
                            children: [
                              BarcodeWidget(
                                barcode: Barcode.code128(),
                                data: trackingNumber,
                                width: double.infinity,
                                height: 92,
                                drawText: false,
                                color: Colors.black,
                                backgroundColor: Colors.white,
                              ),
                              const SizedBox(height: 12),
                              SelectableText(
                                trackingNumber,
                                textAlign: TextAlign.center,
                                style: AppFonts.style(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.25, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tx(
                            "Tunjukkan barcode ini ke CS/admin. Setelah discan, order masuk proses dan tidak bisa dibatalkan.",
                            "Show this barcode to CS/admin. After scanning, the order will be processed and cannot be cancelled.",
                          ),
                          textAlign: TextAlign.center,
                          style: AppFonts.style(fontSize: 13, height: 1.35, fontWeight: FontWeight.w600, color: secondaryText),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: _hoverScaleButton(
                                onTap: () => Navigator.pop(dialogContext),
                                child: Container(
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.50),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                                      width: 0.9,
                                    ),
                                  ),
                                  child: Text(tx("Tutup", "Close"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _hoverScaleButton(
                                onTap: () async {
                                  Navigator.pop(dialogContext);
                                  await _scanShipment(trackingNumber: trackingNumber);
                                },
                                child: Container(
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF007AFF),
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(color: const Color(0xFF007AFF).withOpacity(0.22), blurRadius: 18, spreadRadius: -8, offset: const Offset(0, 9)),
                                    ],
                                  ),
                                  child: Text(tx("Sudah Discan", "Scanned"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCancelDialog(String trackingNumber) {
    String selectedReason = tx(
      "Salah memasukkan alamat pengirim/penerima",
      "Wrong sender/recipient address",
    );

    final reasons = [
      tx("Salah memasukkan alamat pengirim/penerima", "Wrong sender/recipient address"),
      tx("Salah memasukkan nomor telepon", "Wrong phone number"),
      tx("Salah memilih layanan pengiriman", "Wrong shipping service"),
      tx("Salah memasukkan berat paket", "Wrong package weight"),
      tx("Ingin membuat order baru", "Want to create a new order"),
    ];

    showDialog(
      context: context,
      barrierColor: isDarkMode
          ? Colors.black.withOpacity(0.62)
          : const Color(0xFF1D1D1F).withOpacity(0.38),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.105)
                              : const Color(0xFFF8F5F6).withOpacity(0.86),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isDarkMode ? Colors.white.withOpacity(0.16) : Colors.white.withOpacity(0.88),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(isDarkMode ? 0.34 : 0.16),
                              blurRadius: 36,
                              spreadRadius: -14,
                              offset: const Offset(0, 22),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFF3B30).withOpacity(isDarkMode ? 0.18 : 0.12),
                                border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.20)),
                              ),
                              child: const Icon(Icons.close_rounded, color: Color(0xFFFF3B30), size: 32),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              tx("Batalkan Order?", "Cancel Order?"),
                              textAlign: TextAlign.center,
                              style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: primaryText),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tx(
                                "Order hanya bisa dibatalkan sebelum discan oleh admin.",
                                "Orders can only be cancelled before being scanned by admin.",
                              ),
                              textAlign: TextAlign.center,
                              style: AppFonts.style(fontSize: 13.5, height: 1.35, fontWeight: FontWeight.w600, color: secondaryText),
                            ),
                            const SizedBox(height: 18),
                            Column(
                              children: reasons.map((reason) {
                                final selected = selectedReason == reason;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _hoverScaleButton(
                                    onTap: () {
                                      setDialogState(() {
                                        selectedReason = reason;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 160),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? const Color(0xFFFF3B30).withOpacity(isDarkMode ? 0.18 : 0.10)
                                            : isDarkMode
                                                ? Colors.white.withOpacity(0.065)
                                                : Colors.white.withOpacity(0.58),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: selected
                                              ? const Color(0xFFFF3B30).withOpacity(0.35)
                                              : Colors.white.withOpacity(isDarkMode ? 0.08 : 0.64),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            selected ? Icons.radio_button_checked : Icons.radio_button_off,
                                            color: selected ? const Color(0xFFFF3B30) : secondaryText,
                                            size: 19,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(reason, style: AppFonts.style(fontSize: 13.5, fontWeight: FontWeight.w700, color: primaryText)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _hoverScaleButton(
                                    onTap: () => Navigator.pop(dialogContext),
                                    child: Container(
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isDarkMode ? Colors.white.withOpacity(0.075) : Colors.white.withOpacity(0.48),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: isDarkMode ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
                                          width: 0.9,
                                        ),
                                      ),
                                      child: Text(tx("Kembali", "Back"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w800, color: primaryText)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _hoverScaleButton(
                                    onTap: () async {
                                      Navigator.pop(dialogContext);
                                      await _cancelShipment(
                                        trackingNumber: trackingNumber,
                                        reason: selectedReason,
                                      );
                                    },
                                    child: Container(
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF3B30),
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(color: const Color(0xFFFF3B30).withOpacity(0.24), blurRadius: 18, spreadRadius: -8, offset: const Offset(0, 9)),
                                        ],
                                      ),
                                      child: Text(tx("Batalkan", "Cancel"), style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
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

  BoxDecoration _cardDecoration({double radius = 28}) {
    return BoxDecoration(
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
        color: isDarkMode ? Colors.white.withOpacity(0.12) : Colors.white.withOpacity(0.56),
        width: 0.9,
      ),
      boxShadow: [
        BoxShadow(
          color: isDarkMode ? Colors.black.withOpacity(0.14) : Colors.black.withOpacity(0.035),
          blurRadius: 22,
          spreadRadius: -10,
          offset: const Offset(0, 12),
        ),
      ],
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
          decoration: _cardDecoration(radius: radius),
          child: child,
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case "Pending":
        return tr("pending");
      case "Pickup Requested":
        return tx("Menunggu Pickup", "Pickup Requested");
      case "Dropoff Requested":
        return tx("Menunggu Dropoff", "Dropoff Requested");
      case "Dropoff Processed":
        return tx("Dropoff Diproses", "Dropoff Processed");
      case "Processing":
        return tx("Dropoff Diproses", "Dropoff Processed");
      case "Picked Up":
        return tr("pickedUp");
      case "In Transit":
        return tr("inTransit");
      case "Arrived at Sorting Center":
        return tr("arrivedAtSortingCenter");
      case "Out for Delivery":
        return tr("outForDelivery");
      case "Delivered":
        return tr("delivered");
      case "Delayed":
        return tr("delayed");
      case "Cancelled":
        return tx("Dibatalkan", "Cancelled");
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case "Delivered":
        return const Color(0xFF34C759);
      case "Delayed":
        return const Color(0xFFFF9500);
      case "Cancelled":
        return const Color(0xFF1D1D1F);
      case "Dropoff Processed":
      case "Processing":
      case "In Transit":
      case "Picked Up":
      case "Arrived at Sorting Center":
      case "Out for Delivery":
        return const Color(0xFFFF9500);
      case "Pending":
      case "Pickup Requested":
      case "Dropoff Requested":
        return const Color(0xFF007AFF);
      default:
        return const Color(0xFF007AFF);
    }
  }

  Widget _buildHeaderCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr("history"),
            style: AppFonts.style(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.8, color: primaryText),
          ),
          const SizedBox(height: 8),
          Text(
            tr("recentShipments"),
            style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w500, color: secondaryText),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: filters.map((filter) {
                final isSelected = selectedStatus == filter["value"];
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _hoverScaleButton(
                    onTap: () => _changeFilter(filter["value"]!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFF3B30)
                            : isDarkMode
                                ? Colors.white.withOpacity(0.08)
                                : Colors.white.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white.withOpacity(0.24)
                              : Colors.white.withOpacity(isDarkMode ? 0.10 : 0.75),
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: const Color(0xFFFF3B30).withOpacity(0.30), blurRadius: 18, spreadRadius: -4, offset: const Offset(0, 8))]
                            : [],
                      ),
                      child: Text(
                        tr(filter["labelKey"]!),
                        style: AppFonts.style(fontSize: 14, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : primaryText),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyButton(String trackingNumber) {
    return _hoverScaleButton(
      onTap: () => _copyTrackingNumber(trackingNumber),
      child: Tooltip(
        message: tx("Salin nomor resi", "Copy tracking number"),
        child: Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            color: const Color(0xFF007AFF).withOpacity(isDarkMode ? 0.18 : 0.11),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF007AFF).withOpacity(0.18), width: 0.9),
          ),
          child: const Icon(Icons.copy_rounded, color: Color(0xFF007AFF), size: 16),
        ),
      ),
    );
  }

  Widget _buildRatedBadge(int rating) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFF9500).withOpacity(isDarkMode ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFF9500).withOpacity(0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFF9500), size: 14),
          const SizedBox(width: 4),
          Text(
            rating > 0 ? tx("Sudah dinilai • $rating", "Rated • $rating") : tx("Sudah dinilai", "Rated"),
            style: AppFonts.style(fontSize: 11.5, fontWeight: FontWeight.w900, color: const Color(0xFFFF9500)),
          ),
        ],
      ),
    );
  }

  Widget _buildRateHint() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF34C759).withOpacity(isDarkMode ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF34C759).withOpacity(0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_outline_rounded, color: Color(0xFF34C759), size: 14),
          const SizedBox(width: 4),
          Text(
            tx("Klik untuk rating", "Click to rate"),
            style: AppFonts.style(fontSize: 11.5, fontWeight: FontWeight.w900, color: const Color(0xFF34C759)),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingOptionsHint(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _hoverScaleButton(
        onTap: () => _showWaitingOrderOptions(item),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF007AFF).withOpacity(isDarkMode ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFF007AFF).withOpacity(0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_2_rounded, color: Color(0xFF007AFF), size: 14),
              const SizedBox(width: 4),
              Text(
                tx("Klik untuk opsi", "Click for options"),
                style: AppFonts.style(fontSize: 11.5, fontWeight: FontWeight.w900, color: const Color(0xFF007AFF)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 46),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.70),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(isDarkMode ? 0.08 : 0.56)),
            ),
            child: Icon(Icons.inventory_2_outlined, size: 34, color: secondaryText),
          ),
          const SizedBox(height: 18),
          Text(
            tr("emptyOrders"),
            textAlign: TextAlign.center,
            style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.4, color: primaryText),
          ),
          const SizedBox(height: 8),
          Text(
            tr("emptyOrdersSubtitle"),
            textAlign: TextAlign.center,
            style: AppFonts.style(fontSize: 14, height: 1.35, fontWeight: FontWeight.w500, color: secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildShipmentCardContent(Map<String, dynamic> item) {
    final trackingNumber = item["tracking_number"]?.toString() ?? "-";
    final originCity = item["origin_city"]?.toString() ?? "-";
    final destinationCity = item["destination_city"]?.toString() ?? "-";
    final serviceType = _serviceLabel(item["service_type"]?.toString());
    final status = item["status"]?.toString() ?? "-";
    final estimatedDelivery = item["estimated_delivery"]?.toString() ?? "-";

    final statusColor = _serviceColor(serviceType, status: status);
    final showReceiptNumber = _canShowReceiptNumber(status);
    final titleText = showReceiptNumber ? trackingNumber : _hiddenReceiptTitle(status);
    final alreadyRated = _ratedTrackingNumbers.contains(trackingNumber);
    final canRate = _canRateShipment(trackingNumber: trackingNumber, status: status);
    final rating = _ratings[trackingNumber] ?? 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(isDarkMode ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withOpacity(isDarkMode ? 0.12 : 0.08)),
          ),
          child: Icon(Icons.local_shipping_rounded, color: statusColor, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      titleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w900, color: primaryText),
                    ),
                  ),
                  if (showReceiptNumber) ...[
                    const SizedBox(width: 8),
                    _buildCopyButton(trackingNumber),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "$originCity → $destinationCity",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w600, color: secondaryText),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 17, color: secondaryText),
                      const SizedBox(width: 6),
                      Text(serviceType, style: AppFonts.style(fontSize: 13.5, fontWeight: FontWeight.w600, color: secondaryText)),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 17, color: secondaryText),
                      const SizedBox(width: 6),
                      Text(estimatedDelivery, style: AppFonts.style(fontSize: 13.5, fontWeight: FontWeight.w600, color: secondaryText)),
                    ],
                  ),
                ],
              ),
              if (canRate) _buildRateHint(),
              if (alreadyRated) _buildRatedBadge(rating),
              if (_canCancelShipment(status)) _buildWaitingOptionsHint(item),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(isDarkMode ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: statusColor.withOpacity(isDarkMode ? 0.16 : 0.10)),
          ),
          child: Text(
            _statusLabel(status),
            style: AppFonts.style(fontSize: 12.5, fontWeight: FontWeight.w900, color: statusColor),
          ),
        ),
      ],
    );
  }

  Widget _buildShipmentCard(Map<String, dynamic> item) {
    final card = _glassCard(
      radius: 28,
      padding: const EdgeInsets.all(18),
      child: _buildShipmentCardContent(item),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _hoverScaleButton(
        onTap: () => _showOrderDetailDialog(item),
        child: card,
      ),
    );
  }

  Widget _buildErrorState() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
      child: Column(
        children: [
          const Icon(CupertinoIcons.exclamationmark_triangle_fill, color: Color(0xFFFF3B30), size: 36),
          const SizedBox(height: 14),
          Text(
            tr("failedLoadOrders"),
            textAlign: TextAlign.center,
            style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w900, color: primaryText),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> shipments) {
    if (shipments.isEmpty) return _buildEmptyState();
    return Column(children: shipments.map(_buildShipmentCard).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('history-scroll'),
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 22),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _shipmentsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _glassCard(
                      radius: 30,
                      padding: const EdgeInsets.all(42),
                      child: const Center(child: CupertinoActivityIndicator(radius: 15)),
                    );
                  }
                  if (snapshot.hasError) return _buildErrorState();
                  return _buildOrdersList(snapshot.data ?? []);
                },
              ),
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
      cursor: widget.onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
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
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _isPressed = true),
        onTapUp: widget.onTap == null ? null : (_) => setState(() => _isPressed = false),
        onTapCancel: widget.onTap == null ? null : () => setState(() => _isPressed = false),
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
