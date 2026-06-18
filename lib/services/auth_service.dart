import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _userKey = "ajp_current_user";
  static Map<String, dynamic>? currentUser;

  // ─── Getters ─────────────────────────────────────────────────────────
  static String? get currentUserId => _auth.currentUser?.uid;
  static bool get isLoggedIn => _auth.currentUser != null;

  static Future<User?> _waitForFirebaseUser() async {
    final current = _auth.currentUser;
    if (current != null) return current;

    try {
      return await _auth
          .authStateChanges()
          .first
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      return _auth.currentUser;
    }
  }

  static String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Email tidak ditemukan';
      case 'wrong-password':
        return 'Password salah';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'weak-password':
        return 'Password terlalu lemah';
      case 'invalid-credential':
        return 'Email atau password salah';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi';
    }
  }

  // ─── Sanitize Timestamp & GeoPoint agar bisa di-encode ke JSON ───────
  static Map<String, dynamic> _sanitizeForStorage(Map<String, dynamic> data) {
    return data.map((key, value) {
      if (value is Timestamp) {
        return MapEntry(key, value.toDate().toIso8601String());
      }
      if (value is GeoPoint) {
        return MapEntry(key, '${value.latitude},${value.longitude}');
      }
      return MapEntry(key, value);
    });
  }

  // ─── Init session saat app dibuka ────────────────────────────────────
  static Future<void> initSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString(_userKey);

    if (savedUser != null && savedUser.isNotEmpty) {
      currentUser = Map<String, dynamic>.from(jsonDecode(savedUser));
    }

    // Web Firebase Auth butuh waktu singkat untuk restore session lokal.
    final firebaseUser = await _waitForFirebaseUser();
    if (firebaseUser != null) {
      try {
        await getProfile();
      } catch (_) {}
    }
  }

  // ✅ DIUPDATE: Sanitize dulu sebelum encode ke JSON
  static Future<void> _saveSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    final sanitized = _sanitizeForStorage(user);
    await prefs.setString(_userKey, jsonEncode(sanitized));
    currentUser = sanitized;
  }

  // ─── Logout ──────────────────────────────────────────────────────────
  static Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    currentUser = null;
  }

  // ─── Register ────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      // 1. Buat akun di Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final now = Timestamp.now();

      // 2. Simpan data user ke Firestore
      final userData = {
        'full_name': fullName,
        'email': email,
        'phone_number': phoneNumber,
        'profile_photo': '',
        'role': 'customer',
        'created_at': now,
        'updated_at': now,
      };

      await _db.collection('users').doc(uid).set(userData);

      // 3. Simpan session lokal
      final sessionData = {'id': uid, ...userData};
      await _saveSession(sessionData);

      return {'success': true, 'data': sessionData};
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  // ─── Login ───────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Login via Firebase Auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // 2. Ambil data user dari Firestore
      final doc = await _db.collection('users').doc(uid).get();

      if (!doc.exists) {
        throw Exception('Data user tidak ditemukan');
      }

      final userData = {'id': uid, ...doc.data()!};
      await _saveSession(userData);

      return {'success': true, 'data': userData};
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  // ─── Get Profile ─────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile() async {
    final uid = currentUserId;
    if (uid == null) throw Exception('User belum login');

    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) throw Exception('Profil tidak ditemukan');

    final userData = {'id': uid, ...doc.data()!};
    await _saveSession(userData);

    return userData;
  }

  // ─── Update Profile ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? email,
    String? phoneNumber,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw Exception('User belum login');

    final data = <String, dynamic>{
      'updated_at': Timestamp.now(),
    };

    if (fullName != null) data['full_name'] = fullName;
    if (email != null) data['email'] = email;
    if (phoneNumber != null) data['phone_number'] = phoneNumber;

    await _db.collection('users').doc(uid).update(data);

    // Update email di Firebase Auth juga kalau berubah
    if (email != null) {
      await _auth.currentUser!.verifyBeforeUpdateEmail(email);
    }

    return await getProfile();
  }

  // ─── Update Profile Photo ─────────────────────────────────────────────
  static Future<Map<String, dynamic>> updateProfilePhoto({
    required String downloadUrl,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw Exception('User belum login');

    await _db.collection('users').doc(uid).update({
      'profile_photo': downloadUrl,
      'updated_at': Timestamp.now(),
    });

    return await getProfile();
  }

  // ─── Change Password ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User belum login');

    // Re-authenticate dulu sebelum ganti password
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);

    // Ganti password
    await user.updatePassword(newPassword);

    return {'success': true, 'message': 'Password berhasil diubah'};
  }
}
