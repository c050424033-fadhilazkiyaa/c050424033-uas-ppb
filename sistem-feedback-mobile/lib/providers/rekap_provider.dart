import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/rekap_model.dart';
import '../services/api_service.dart';

// ─── Rekap per Kelas ──────────────────────────────────────────────────────────

final rekapKelasProvider = FutureProvider.family<RekapModel, ({int kelasId, int? periodeId})>((ref, params) async {
  final api      = ref.read(apiServiceProvider);
  final response = await api.getRekapKelas(params.kelasId, periodeId: params.periodeId);
  return RekapModel.fromJson(response.data as Map<String, dynamic>);
});

// ─── Rekap Semua Kelas (Admin) ────────────────────────────────────────────────

final rekapSemuaProvider = FutureProvider.family<List<Map<String, dynamic>>, int?>((ref, periodeId) async {
  final api      = ref.read(apiServiceProvider);
  final response = await api.getRekapSemua(periodeId: periodeId);
  final data     = response.data['data'] as Map<String, dynamic>;
  return (data['kelas'] as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList();
});

