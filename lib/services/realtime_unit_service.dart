import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

import '../database/java_city_unit_seed.dart';

class RealtimeUnitService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;

  static DatabaseReference get _unitsRef =>
      _database.ref('delivery_units');

  static Future<int> seedJavaCityUnits({bool overwrite = false}) async {
    final units = JavaCityUnitSeed.buildAllUnits();
    var written = 0;

    for (final unit in units) {
      final id = unit['id']?.toString() ?? '';
      if (id.isEmpty) continue;

      final ref = _unitsRef.child(id);
      final snapshot = await ref.get();

      if (snapshot.exists && !overwrite) continue;

      final payload = Map<String, dynamic>.from(unit);
      payload['updated_at'] = ServerValue.timestamp;

      await ref.set(payload);
      written++;
    }

    return written;
  }

  static Future<Map<String, dynamic>?> getUnitForCity(String city) async {
    final key = JavaCityUnitSeed.cityKey(city);
    final snapshot = await _unitsRef.child(key).get();

    if (!snapshot.exists || snapshot.value == null) return null;
    return _asStringMap(snapshot.value);
  }

  static Stream<Map<String, dynamic>?> watchUnitForCity(String city) {
    final key = JavaCityUnitSeed.cityKey(city);
    return _unitsRef.child(key).onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return null;
      return _asStringMap(event.snapshot.value);
    });
  }

  static Future<void> updateUnitLocation({
    required String city,
    required double latitude,
    required double longitude,
    String? locationName,
    String status = 'available',
  }) async {
    final key = JavaCityUnitSeed.cityKey(city);
    final update = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'updated_at': ServerValue.timestamp,
    };

    if (locationName != null && locationName.trim().isNotEmpty) {
      update['location_name'] = locationName.trim();
    }

    await _unitsRef.child(key).update(update);
  }

  static Future<Map<String, dynamic>?> assignmentForCity(String city) async {
    final unit = await getUnitForCity(city);
    if (unit == null) return null;
    return toShipmentAssignment(unit);
  }

  static Map<String, dynamic> toShipmentAssignment(Map<String, dynamic> unit) {
    final latitude = _toDouble(unit['latitude']);
    final longitude = _toDouble(unit['longitude']);

    return {
      'driver': _text(unit['driver_name']),
      'phone': _text(unit['driver_phone']),
      'unit': _text(unit['unit_type']),
      'plate': _text(unit['plate_number']),
      'locationName': _text(unit['location_name'], fallback: _text(unit['city'])),
      'location': GeoPoint(latitude, longitude),
      'distance': _text(unit['distance_label']),
      'city': _text(unit['city']),
      'province': _text(unit['province']),
      'unit_status': _text(unit['status']),
    };
  }

  static Future<void> assignCityUnitToShipment({
    required DocumentReference<Map<String, dynamic>> shipmentRef,
    required String city,
  }) async {
    final assignment = await assignmentForCity(city);
    if (assignment == null) return;

    await shipmentRef.update({
      'truck_driver': assignment['driver'],
      'truck_phone': assignment['phone'],
      'truck_unit': assignment['unit'],
      'truck_plate': assignment['plate'],
      'truck_location_name': assignment['locationName'],
      'truck_location': assignment['location'],
      'truck_distance': assignment['distance'],
      'unit_city': assignment['city'],
      'unit_province': assignment['province'],
      'unit_status': assignment['unit_status'],
      'location_updated_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  static Map<String, dynamic> _asStringMap(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key.toString(), item),
      );
    }
    return <String, dynamic>{};
  }

  static String _text(dynamic value, {String fallback = '-'}) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') return fallback;
    return text;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
