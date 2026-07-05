import 'user_model.dart';

class MataKuliahModel {
  final int id;
  final String kodeMk;
  final String namaMk;
  final int sks;
  final int semester;

  const MataKuliahModel({
    required this.id,
    required this.kodeMk,
    required this.namaMk,
    required this.sks,
    required this.semester,
  });

  factory MataKuliahModel.fromJson(Map<String, dynamic> json) {
    return MataKuliahModel(
      id:       json['id'] as int,
      kodeMk:   json['kode_mk'] as String,
      namaMk:   json['nama_mk'] as String,
      sks:      json['sks'] as int,
      semester: json['semester'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':       id,
        'kode_mk':  kodeMk,
        'nama_mk':  namaMk,
        'sks':      sks,
        'semester': semester,
      };
}

class KelasModel {
  final int id;
  final String tahunAjaran;
  final MataKuliahModel? mataKuliah;
  final UserModel? dosen;
  final int? jumlahMahasiswa;
  final bool? sudahFeedback;

  const KelasModel({
    required this.id,
    required this.tahunAjaran,
    this.mataKuliah,
    this.dosen,
    this.jumlahMahasiswa,
    this.sudahFeedback,
  });

  factory KelasModel.fromJson(Map<String, dynamic> json) {
    return KelasModel(
      id:              json['id'] as int,
      tahunAjaran:     json['tahun_ajaran'] as String,
      mataKuliah:      json['mata_kuliah'] != null
          ? MataKuliahModel.fromJson(json['mata_kuliah'] as Map<String, dynamic>)
          : null,
      dosen:           json['dosen'] != null
          ? UserModel.fromJson(json['dosen'] as Map<String, dynamic>)
          : null,
      jumlahMahasiswa: json['jumlah_mahasiswa'] as int?,
      sudahFeedback:   json['sudah_feedback'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':              id,
        'tahun_ajaran':    tahunAjaran,
        'mata_kuliah':     mataKuliah?.toJson(),
        'dosen':           dosen?.toJson(),
        'jumlah_mahasiswa':jumlahMahasiswa,
        'sudah_feedback':  sudahFeedback,
      };

  String get displayName =>
      mataKuliah != null ? '${mataKuliah!.namaMk} (${mataKuliah!.kodeMk})' : 'Kelas #$id';
}

