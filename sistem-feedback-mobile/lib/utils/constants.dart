import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Konfigurasi global aplikasi
class AppConfig {
  AppConfig._();

  // Base URL API Laravel otomatis menyesuaikan platform
  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000/api';
    return 'http://127.0.0.1:8000/api';
  }
  static const Duration connectTimeout = Duration(seconds: 5);
  static const Duration receiveTimeout = Duration(seconds: 10);

  static const String tokenKey = 'auth_token';
  static const String userKey  = 'auth_user';
}

/// Nama route Go Router
class AppRoutes {
  AppRoutes._();

  static const String splash           = '/';
  static const String login            = '/login';
  static const String register         = '/register';
  static const String mahasiswaHome    = '/mahasiswa/home';
  static const String mahasiswaFeedback = '/mahasiswa/feedback-list';
  static const String formFeedback     = '/mahasiswa/feedback/:kelasId';
  static const String riwayatFeedback  = '/mahasiswa/riwayat';
  static const String mahasiswaProfil  = '/mahasiswa/profil';
  static const String dosenHome        = '/dosen/home';
  static const String rekapKelas       = '/dosen/rekap/:kelasId';
  static const String adminDashboard   = '/admin/dashboard';
}

/// Nilai warna primer (untuk backward compat jika ada referensi lama)
class AppColorValues {
  AppColorValues._();

  static const int primaryValue   = 0xFF4361EE;
  static const int secondaryValue = 0xFF7209B7;
}


