class AuthErrorHandler {
  static String getMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Email tidak ditemukan';

      case 'wrong-password':
        return 'Password salah';

      case 'invalid-email':
        return 'Format email tidak valid';

      case 'email-already-in-use':
        return 'Email sudah terdaftar';

      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter)';

      case 'invalid-credential':
        return 'Email atau password salah';

      case 'network-request-failed':
        return 'Tidak ada koneksi internet';

      default:
        return 'Terjadi kesalahan, coba lagi';
    }
  }
}