class PertanyaanModel {
  final int id;
  final String kategori;
  final String tipe; // skala_1_5 | pilihan_ganda | esai
  final String isiPertanyaan;
  final List<String>? opsiJawaban;
  final int urutan;
  final bool isAktif;

  const PertanyaanModel({
    required this.id,
    required this.kategori,
    required this.tipe,
    required this.isiPertanyaan,
    this.opsiJawaban,
    required this.urutan,
    required this.isAktif,
  });

  factory PertanyaanModel.fromJson(Map<String, dynamic> json) {
    return PertanyaanModel(
      id:             json['id'] as int,
      kategori:       json['kategori'] as String,
      tipe:           json['tipe'] as String,
      isiPertanyaan:  json['isi_pertanyaan'] as String,
      opsiJawaban:    (json['opsi_jawaban'] as List<dynamic>?)
                          ?.map((e) => e as String)
                          .toList(),
      urutan:         json['urutan'] as int? ?? 0,
      isAktif:        json['is_aktif'] as bool? ?? true,
    );
  }

  bool get isSkala        => tipe == 'skala_1_5';
  bool get isPilihanGanda => tipe == 'pilihan_ganda';
  bool get isEsai         => tipe == 'esai';
}

class PeriodeFeedbackModel {
  final int id;
  final String namaPeriode;
  final String tanggalMulai;
  final String tanggalSelesai;
  final bool isAktif;
  final bool sedangBerjalan;

  const PeriodeFeedbackModel({
    required this.id,
    required this.namaPeriode,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.isAktif,
    required this.sedangBerjalan,
  });

  factory PeriodeFeedbackModel.fromJson(Map<String, dynamic> json) {
    return PeriodeFeedbackModel(
      id:              json['id'] as int,
      namaPeriode:     json['nama_periode'] as String,
      tanggalMulai:    json['tanggal_mulai'] as String,
      tanggalSelesai:  json['tanggal_selesai'] as String,
      isAktif:         json['is_aktif'] as bool? ?? false,
      sedangBerjalan:  json['sedang_berjalan'] as bool? ?? false,
    );
  }
}

