import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/kelas_model.dart';
import '../services/api_service.dart';

// ─── State ────────────────────────────────────────────────────────────────────

class KelasState {
  final List<KelasModel> kelasList;
  final bool isLoading;
  final String? errorMessage;
  final int currentPage;
  final int lastPage;

  const KelasState({
    this.kelasList     = const [],
    this.isLoading     = false,
    this.errorMessage,
    this.currentPage   = 1,
    this.lastPage      = 1,
  });

  KelasState copyWith({
    List<KelasModel>? kelasList,
    bool? isLoading,
    String? errorMessage,
    int? currentPage,
    int? lastPage,
  }) {
    return KelasState(
      kelasList:    kelasList    ?? this.kelasList,
      isLoading:    isLoading    ?? this.isLoading,
      errorMessage: errorMessage,
      currentPage:  currentPage  ?? this.currentPage,
      lastPage:     lastPage     ?? this.lastPage,
    );
  }

  bool get hasNextPage => currentPage < lastPage;
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class KelasNotifier extends StateNotifier<KelasState> {
  final ApiService _api;

  KelasNotifier(this._api) : super(const KelasState()) {
    fetchKelas();
  }

  Future<void> fetchKelas({bool refresh = true}) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    if (refresh) {
      state = state.copyWith(kelasList: [], currentPage: 1);
    }

    try {
      final response = await _api.getKelas(page: refresh ? 1 : state.currentPage + 1);
      final data     = response.data['data'] as List<dynamic>;
      final meta     = response.data['meta'] as Map<String, dynamic>?;

      final newList  = data.map((e) => KelasModel.fromJson(e as Map<String, dynamic>)).toList();

      state = state.copyWith(
        kelasList:   refresh ? newList : [...state.kelasList, ...newList],
        isLoading:   false,
        currentPage: meta?['current_page'] as int? ?? 1,
        lastPage:    meta?['last_page']    as int? ?? 1,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading:    false,
        errorMessage: e.response?.data?['message'] as String? ?? 'Gagal memuat kelas.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.hasNextPage) await fetchKelas(refresh: false);
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final kelasProvider = StateNotifierProvider.autoDispose<KelasNotifier, KelasState>((ref) {
  return KelasNotifier(ref.read(apiServiceProvider));
});

