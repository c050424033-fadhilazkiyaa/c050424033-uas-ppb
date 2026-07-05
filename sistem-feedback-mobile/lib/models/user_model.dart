class UserModel {
  final int id;
  final String name;
  final String email;
  final String nimNidn;
  final int? angkatan;
  final String? jurusan;
  final String role;
  final String? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.nimNidn,
    this.angkatan,
    this.jurusan,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:        json['id'] as int,
      name:      json['name'] as String,
      email:     json['email'] as String,
      nimNidn:   json['nim_nidn'] as String? ?? '',
      angkatan:  json['angkatan'] as int?,
      jurusan:   json['jurusan'] as String?,
      role:      json['role'] as String? ?? 'mahasiswa',
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':         id,
        'name':       name,
        'email':      email,
        'nim_nidn':   nimNidn,
        'angkatan':   angkatan,
        'jurusan':    jurusan,
        'role':       role,
        'created_at': createdAt,
      };

  bool get isAdmin    => role == 'admin';
  bool get isDosen    => role == 'dosen';
  bool get isMahasiswa => role == 'mahasiswa';

  @override
  String toString() => 'UserModel(id: $id, name: $name, role: $role)';
}

