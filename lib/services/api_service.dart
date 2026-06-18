import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ApiService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const List<Map<String, dynamic>> _serviceTypes = [
    {
      'code': 'REGULAR',
      'name': 'Regular',
      'description': 'Pengiriman standar dengan estimasi normal.',
      'min_weight': 1.0,
      'base_price': 10000.0,
      'price_per_kg': 4000.0,
      'estimated_days': '2-4 hari',
      'is_active': true,
    },
    {
      'code': 'EXPRESS',
      'name': 'Express',
      'description': 'Pengiriman cepat untuk paket prioritas.',
      'min_weight': 1.0,
      'base_price': 18000.0,
      'price_per_kg': 7000.0,
      'estimated_days': '1-2 hari',
      'is_active': true,
    },
    {
      'code': 'ECONOMY',
      'name': 'Economy',
      'description': 'Pengiriman hemat untuk paket non-urgent.',
      'min_weight': 1.0,
      'base_price': 8000.0,
      'price_per_kg': 3000.0,
      'estimated_days': '3-6 hari',
      'is_active': true,
    },
    {
      'code': 'CARGO',
      'name': 'Cargo',
      'description': 'Pengiriman barang besar dan berat.',
      'min_weight': 5.0,
      'base_price': 35000.0,
      'price_per_kg': 5000.0,
      'estimated_days': '3-7 hari',
      'is_active': true,
    },
  ];

  static String get _currentUserId {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('User belum login');
    }
    return uid;
  }

  static Map<String, dynamic> _withDocId(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return {'id': doc.id, ...doc.data()};
  }

  static Future<Map<String, dynamic>> getDashboardSummary() async {
    final snapshot = await _db
        .collection('shipments')
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('created_at', descending: true)
        .get();

    final shipments = snapshot.docs.map(_withDocId).toList();

    int countByStatus(String status) {
      return shipments.where((item) => item['status'] == status).length;
    }

    final recentShipments = shipments.take(5).toList();

    return {
      'success': true,
      'message': 'Dashboard summary berhasil dimuat',
      'data': {
        'summary': {
          'total_shipments': shipments.length,
          'pending': countByStatus('Pending') +
              countByStatus('Pickup Requested') +
              countByStatus('Dropoff Requested'),
          'processing': countByStatus('Processing'),
          'picked_up': countByStatus('Picked Up'),
          'in_transit': countByStatus('In Transit'),
          'out_for_delivery': countByStatus('Out for Delivery'),
          'delivered': countByStatus('Delivered'),
          'delayed': countByStatus('Delayed'),
          'cancelled': countByStatus('Cancelled'),
        },
        'recent_shipments': recentShipments,
        'service_types': _serviceTypes,
      },
    };
  }

  static Future<Map<String, dynamic>> getShipments() async {
    final snapshot = await _db
        .collection('shipments')
        .where('user_id', isEqualTo: _currentUserId)
        .orderBy('created_at', descending: true)
        .get();

    return {
      'success': true,
      'message': 'Data pengiriman berhasil diambil',
      'data': snapshot.docs.map(_withDocId).toList(),
    };
  }

  static Future<Map<String, dynamic>> createShipment({
    required String trackingNumber,
    required String senderName,
    required String receiverName,
    required String origin,
    required String destination,
    required String serviceType,
    required double weight,
    String status = 'Pending',
    String? estimatedDelivery,
  }) async {
    final normalizedTrackingNumber = trackingNumber.trim().toUpperCase();
    final now = FieldValue.serverTimestamp();

    final docRef = await _db.collection('shipments').add({
      'user_id': _currentUserId,
      'tracking_number': normalizedTrackingNumber,
      'sender_name': senderName,
      'sender_phone': '',
      'sender_address': origin,
      'receiver_name': receiverName,
      'receiver_phone': '',
      'receiver_address': destination,
      'origin_city': origin,
      'destination_city': destination,
      'service_type': serviceType,
      'package_type': 'Goods',
      'package_description': '',
      'weight': weight,
      'shipping_cost': 0.0,
      'status': status,
      'estimated_delivery': estimatedDelivery,
      'truck_driver': '',
      'truck_plate': '',
      'truck_location': const GeoPoint(0, 0),
      'truck_distance': '',
      'location_updated_at': null,
      'route_step': 0,
      'created_at': now,
      'updated_at': now,
    });

    await docRef.collection('tracking_logs').add({
      'status': status,
      'location': origin,
      'description': 'Pengiriman berhasil dibuat.',
      'created_at': FieldValue.serverTimestamp(),
    });

    return {
      'success': true,
      'message': 'Pengiriman berhasil dibuat',
      'data': {
        'id': docRef.id,
        'tracking_number': normalizedTrackingNumber,
        'status': status,
      },
    };
  }
}
