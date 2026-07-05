import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/constants.dart';

// ─── Provider ─────────────────────────────────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// ─── ApiService ───────────────────────────────────────────────────────────────

class ApiService {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  /// Token yang di-cache di memory supaya tidak perlu baca secure storage
  /// setiap kali ada request (FlutterSecureStorage lambat di Android).
  static String? _cachedToken;

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: AppConfig.connectTimeout,
          receiveTimeout: AppConfig.receiveTimeout,
          headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        )),
        _storage = const FlutterSecureStorage() {
    _dio.interceptors.addAll([_AuthInterceptor(this), _LogInterceptor()]);
    // Pre-load token dari secure storage ke memory (sekali saja)
    _loadCachedToken();
  }

  Future<void> _loadCachedToken() async {
    _cachedToken ??= await _storage.read(key: AppConfig.tokenKey);
  }

  /// Simpan token ke secure storage DAN memory cache
  Future<void> saveToken(String token) async {
    _cachedToken = token;
    await _storage.write(key: AppConfig.tokenKey, value: token);
  }

  /// Hapus token dari secure storage DAN memory cache
  Future<void> clearToken() async {
    _cachedToken = null;
    await _storage.delete(key: AppConfig.tokenKey);
  }

  /// Ambil token dari memory cache (instant, tanpa I/O)
  String? get cachedToken => _cachedToken;

  // ── Auth ──────────────────────────────────────────────────────────────────

  Future<Response> login(String email, String password) =>
      _dio.post('/auth/login', data: {'email': email, 'password': password});

  Future<Response> register(Map<String, dynamic> data) =>
      _dio.post('/auth/register', data: data);

  Future<Response> logout() => _dio.post('/auth/logout');

  Future<Response> me() => _dio.get('/auth/me');

  // ── Kelas ─────────────────────────────────────────────────────────────────

  Future<Response> getKelas({int page = 1}) =>
      _dio.get('/kelas', queryParameters: {'page': page});

  Future<Response> getKelasDetail(int kelasId) =>
      _dio.get('/kelas/$kelasId');

  // ── Pertanyaan ────────────────────────────────────────────────────────────

  Future<Response> getPertanyaan() => _dio.get('/pertanyaan');

  // ── Periode Feedback ──────────────────────────────────────────────────────

  Future<Response> getPeriodeAktif() => _dio.get('/periode-feedback/aktif');

  Future<Response> getPeriode({int page = 1}) =>
      _dio.get('/periode-feedback', queryParameters: {'page': page});

  // ── Feedback ──────────────────────────────────────────────────────────────

  Future<Response> submitFeedback(Map<String, dynamic> data) =>
      _dio.post('/feedback', data: data);

  Future<Response> getRiwayatFeedback({int page = 1}) =>
      _dio.get('/feedback/riwayat', queryParameters: {'page': page});

  // ── Rekap ─────────────────────────────────────────────────────────────────

  Future<Response> getRekapKelas(int kelasId, {int? periodeId}) =>
      _dio.get('/rekap/kelas/$kelasId',
          queryParameters: periodeId != null ? {'periode_id': periodeId} : null);

  Future<Response> getRekapSemua({int? periodeId}) =>
      _dio.get('/rekap/semua',
          queryParameters: periodeId != null ? {'periode_id': periodeId} : null);

  // ── Admin: Mata Kuliah ────────────────────────────────────────────────────

  Future<Response> getMataKuliah({int page = 1}) =>
      _dio.get('/mata-kuliah', queryParameters: {'page': page});

  Future<Response> createMataKuliah(Map<String, dynamic> data) =>
      _dio.post('/mata-kuliah', data: data);

  Future<Response> updateMataKuliah(int id, Map<String, dynamic> data) =>
      _dio.put('/mata-kuliah/$id', data: data);

  Future<Response> deleteMataKuliah(int id) =>
      _dio.delete('/mata-kuliah/$id');

  // ── Admin: Periode ────────────────────────────────────────────────────────

  Future<Response> createPeriode(Map<String, dynamic> data) =>
      _dio.post('/periode-feedback', data: data);

  Future<Response> updatePeriode(int id, Map<String, dynamic> data) =>
      _dio.put('/periode-feedback/$id', data: data);
}

// ─── Auth Interceptor ─────────────────────────────────────────────────────────

class _AuthInterceptor extends Interceptor {
  final ApiService _apiService;

  _AuthInterceptor(this._apiService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Baca token dari memory cache (instant!) bukan dari secure storage
    final token = _apiService.cachedToken;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired / invalid → hapus token, redirect ke login
      _apiService.clearToken();
      // Navigasi ke login dilakukan di level Provider (AuthNotifier)
    }
    handler.next(err);
  }
}

// ─── Log Interceptor ─────────────────────────────────────────────────────────

class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('[API] ${options.method} ${options.path}');
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // ignore: avoid_print
    print('[API ERROR] ${err.response?.statusCode} ${err.message}');
    handler.next(err);
  }
}

