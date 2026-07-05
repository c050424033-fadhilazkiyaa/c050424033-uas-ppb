import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/feedback_model.dart';
import '../models/pertanyaan_model.dart';
import '../services/api_service.dart';

// ─── Pertanyaan Provider ─────────────────────────────────────────────────────

final pertanyaanProvider = FutureProvider.autoDispose<List<PertanyaanModel>>((ref) async {
  final api      = ref.read(apiServiceProvider);
  final response = await api.getPertanyaan();
  final data     = response.data['data'] as List<dynamic>;
  return data.map((e) => PertanyaanModel.fromJson(e as Map<String, dynamic>)).toList();
});

final periodeAktifProvider = FutureProvider.autoDispose<PeriodeFeedbackModel?>((ref) async {
  final api = ref.read(apiServiceProvider);
  try {
    final response = await api.getPeriodeAktif();
    return PeriodeFeedbackModel.fromJson(response.data['data'] as Map<String, dynamic>);
  } on DioException catch (e) {
    if (e.response?.statusCode == 404) return null;
    rethrow;
  }
});

// ─── Feedback Submit State ────────────────────────────────────────────────────

class FeedbackState {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  const FeedbackState({
    this.isLoading    = false,
    this.isSuccess    = false,
    this.errorMessage,
  });

  FeedbackState copyWith({bool? isLoading, bool? isSuccess, String? errorMessage}) {
    return FeedbackState(
      isLoading:    isLoading    ?? this.isLoading,
      isSuccess:    isSuccess    ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }
}

class FeedbackNotifier extends StateNotifier<FeedbackState> {
  final ApiService _api;

  FeedbackNotifier(this._api) : super(const FeedbackState());

  Future<void> submit({
    required int kelasId,
    required int periodeId,
    required bool isAnonim,
    required List<Map<String, dynamic>> jawaban,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null, isSuccess: false);

    try {
      await _api.submitFeedback({
        'kelas_id':  kelasId,
        'periode_id':periodeId,
        'is_anonim': isAnonim,
        'jawaban':   jawaban,
      });
      state = state.copyWith(isLoading: false, isSuccess: true);
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg = 'Gagal mengirim feedback.';
      if (data is Map) {
        msg = data['message'] as String? ?? msg;
      }
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  void reset() => state = const FeedbackState();
}

final feedbackProvider = StateNotifierProvider.autoDispose<FeedbackNotifier, FeedbackState>((ref) {
  return FeedbackNotifier(ref.read(apiServiceProvider));
});

// ─── Riwayat Feedback Provider ────────────────────────────────────────────────

final riwayatFeedbackProvider = FutureProvider.autoDispose<List<FeedbackModel>>((ref) async {
  final api      = ref.read(apiServiceProvider);
  final response = await api.getRiwayatFeedback();
  final data     = response.data['data'] as List<dynamic>;
  return data.map((e) => FeedbackModel.fromJson(e as Map<String, dynamic>)).toList();
});

