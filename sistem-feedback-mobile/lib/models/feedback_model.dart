import 'kelas_model.dart';
import 'pertanyaan_model.dart';

class JawabanFeedbackModel {
  final int pertanyaanId;
  final String? isiPertanyaan;
  final String? tipe;
  final String jawaban;

  const JawabanFeedbackModel({
    required this.pertanyaanId,
    this.isiPertanyaan,
    this.tipe,
    required this.jawaban,
  });

  factory JawabanFeedbackModel.fromJson(Map<String, dynamic> json) {
    return JawabanFeedbackModel(
      pertanyaanId:   json['pertanyaan_id'] as int,
      isiPertanyaan:  json['isi_pertanyaan'] as String?,
      tipe:           json['tipe'] as String?,
      jawaban:        json['jawaban'] as String,
    );
  }
}

class FeedbackModel {
  final int id;
  final bool isAnonim;
  final KelasModel? kelas;
  final PeriodeFeedbackModel? periode;
  final List<JawabanFeedbackModel> jawaban;
  final String? createdAt;

  const FeedbackModel({
    required this.id,
    required this.isAnonim,
    this.kelas,
    this.periode,
    required this.jawaban,
    this.createdAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id:        json['id'] as int,
      isAnonim:  json['is_anonim'] as bool? ?? false,
      kelas:     json['kelas'] != null
          ? KelasModel.fromJson(json['kelas'] as Map<String, dynamic>)
          : null,
      periode:   json['periode'] != null
          ? PeriodeFeedbackModel.fromJson(json['periode'] as Map<String, dynamic>)
          : null,
      jawaban:   (json['jawaban'] as List<dynamic>?)
                    ?.map((e) => JawabanFeedbackModel.fromJson(e as Map<String, dynamic>))
                    .toList() ?? [],
      createdAt: json['created_at'] as String?,
    );
  }
}

