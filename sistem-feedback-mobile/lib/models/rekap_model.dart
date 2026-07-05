class RekapSkalaModel {
  final String pertanyaan;
  final double rataRata;
  final int jumlah;

  const RekapSkalaModel({
    required this.pertanyaan,
    required this.rataRata,
    required this.jumlah,
  });

  factory RekapSkalaModel.fromJson(Map<String, dynamic> json) {
    return RekapSkalaModel(
      pertanyaan: json['pertanyaan'] as String,
      rataRata:   (json['rata_rata'] as num).toDouble(),
      jumlah:     json['jumlah'] as int,
    );
  }
}

class RekapPilihanGandaModel {
  final String pertanyaan;
  final List<String> opsi;
  final Map<String, int> distribusi;

  const RekapPilihanGandaModel({
    required this.pertanyaan,
    required this.opsi,
    required this.distribusi,
  });

  factory RekapPilihanGandaModel.fromJson(Map<String, dynamic> json) {
    return RekapPilihanGandaModel(
      pertanyaan:  json['pertanyaan'] as String,
      opsi:        (json['opsi'] as List<dynamic>?)
                       ?.map((e) => e as String).toList() ?? [],
      distribusi:  (json['distribusi'] as Map<String, dynamic>?)
                       ?.map((k, v) => MapEntry(k, v as int)) ?? {},
    );
  }

  int get totalJawaban => distribusi.values.fold(0, (a, b) => a + b);
}

class RekapEsaiModel {
  final String pertanyaan;
  final List<String> jawabanList;

  const RekapEsaiModel({
    required this.pertanyaan,
    required this.jawabanList,
  });

  factory RekapEsaiModel.fromJson(Map<String, dynamic> json) {
    return RekapEsaiModel(
      pertanyaan:  json['pertanyaan'] as String,
      jawabanList: (json['jawaban'] as List<dynamic>?)
                       ?.map((e) => e as String).toList() ?? [],
    );
  }
}

class RekapModel {
  final int totalResponden;
  final List<RekapSkalaModel> rekapSkala;
  final List<RekapPilihanGandaModel> rekapPilihanGanda;
  final List<RekapEsaiModel> rekapEsai;
  final Map<String, dynamic>? kelas;
  final Map<String, dynamic>? periode;

  const RekapModel({
    required this.totalResponden,
    required this.rekapSkala,
    required this.rekapPilihanGanda,
    required this.rekapEsai,
    this.kelas,
    this.periode,
  });

  factory RekapModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return RekapModel(
      totalResponden:    data['total_responden'] as int? ?? 0,
      kelas:             data['kelas'] as Map<String, dynamic>?,
      periode:           data['periode'] as Map<String, dynamic>?,
      rekapSkala:        (data['rekap_skala'] as List<dynamic>?)
                             ?.map((e) => RekapSkalaModel.fromJson(e as Map<String, dynamic>))
                             .toList() ?? [],
      rekapPilihanGanda: (data['rekap_pilihan_ganda'] as List<dynamic>?)
                             ?.map((e) => RekapPilihanGandaModel.fromJson(e as Map<String, dynamic>))
                             .toList() ?? [],
      rekapEsai:         (data['rekap_esai'] as List<dynamic>?)
                             ?.map((e) => RekapEsaiModel.fromJson(e as Map<String, dynamic>))
                             .toList() ?? [],
    );
  }
}

