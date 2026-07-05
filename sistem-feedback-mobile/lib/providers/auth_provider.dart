import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

// ─── State ────────────────────────────────────────────────────────────────────

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status:       status       ?? this.status,
      user:         user         ?? this.user,
      errorMessage: errorMessage,
      isLoading:    isLoading    ?? this.isLoading,
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _api;
  final FlutterSecureStorage _storage;

  AuthNotifier(this._api) :
      _storage = const FlutterSecureStorage(),
      super(const AuthState()) {
    _checkToken();
  }

  Future<void> _checkToken() async {
    // Gunakan cached token dari ApiService (sudah di-load di memory)
    // Ini jauh lebih cepat daripada membaca FlutterSecureStorage lagi
    final token = _api.cachedToken;
    if (token == null) {
      // Fallback: coba baca dari storage jika cache belum siap
      final storedToken = await _storage.read(key: AppConfig.tokenKey);
      if (storedToken == null) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }
    }

    // Cek dulu apakah ada user data yang di-cache di secure storage
    // Ini lebih cepat daripada langsung hit API /me
    try {
      final cachedUser = await _storage.read(key: AppConfig.userKey);
      if (cachedUser != null) {
        final user = UserModel.fromJson(jsonDecode(cachedUser) as Map<String, dynamic>);
        state = state.copyWith(status: AuthStatus.authenticated, user: user);
        // Refresh user data di background (non-blocking)
        _refreshUserInBackground();
        return;
      }
    } catch (_) {
      // Cache rusak, fallback ke API
    }

    try {
      final response = await _api.me();
      final user = UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await _api.clearToken();
      await _storage.delete(key: AppConfig.userKey);
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Refresh user data di background tanpa block UI
  Future<void> _refreshUserInBackground() async {
    try {
      final response = await _api.me();
      final user = UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
      state = state.copyWith(user: user);
      // Update cache
      await _storage.write(key: AppConfig.userKey, value: jsonEncode(user.toJson()));
    } catch (_) {
      // Gagal refresh tidak masalah, pakai data cache
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _api.login(email, password);
      // API mengembalikan: {"success":true, "data":{"user":{...}, "token":"..."}}
      final responseData = response.data['data'] as Map<String, dynamic>;
      final token = responseData['token'] as String;
      final user  = UserModel.fromJson(responseData['user'] as Map<String, dynamic>);

      // Simpan token dan user secara paralel (lebih cepat)
      await Future.wait([
        _api.saveToken(token),
        _storage.write(key: AppConfig.userKey, value: jsonEncode(user.toJson())),
      ]);

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user:   user,
        isLoading: false,
      );
      return true;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Terjadi kesalahan: $e');
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _api.register(data);
      // API mengembalikan: {"success":true, "data":{"user":{...}, "token":"..."}}
      final responseData = response.data['data'] as Map<String, dynamic>;
      final token = responseData['token'] as String;
      final user  = UserModel.fromJson(responseData['user'] as Map<String, dynamic>);

      // Simpan token dan user secara paralel (lebih cepat)
      await Future.wait([
        _api.saveToken(token),
        _storage.write(key: AppConfig.userKey, value: jsonEncode(user.toJson())),
      ]);

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user:   user,
        isLoading: false,
      );
      return true;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Terjadi kesalahan: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    await _api.clearToken();
    await _storage.deleteAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      // Validasi 422
      final errors = data['errors'];
      if (errors is Map) {
        final firstKey = errors.keys.first;
        final firstMsg = (errors[firstKey] as List).first;
        return firstMsg as String;
      }
      return data['message'] as String? ?? 'Terjadi kesalahan.';
    }
    return 'Tidak dapat terhubung ke server.';
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(apiServiceProvider));
});

