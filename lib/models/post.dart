/// Model data untuk entitas Mahasiswa dari RESTful Mock API.
class Mahasiswa {
  final int id;
  final String nim;
  final String nama;
  final String jurusan;
  final int semester;

  const Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    required this.jurusan,
    required this.semester,
  });

  /// Mengubah Map JSON dari respons server menjadi objek [Mahasiswa].
  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      nim: (json['nim'] ?? '').toString(),
      nama: (json['nama'] ?? '').toString(),
      jurusan: (json['jurusan'] ?? '').toString(),
      semester: int.tryParse(json['semester']?.toString() ?? '') ?? 1,
    );
  }

  /// Mengubah objek [Mahasiswa] menjadi Map JSON untuk dikirim lewat POST / PUT.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nim': nim,
      'nama': nama,
      'jurusan': jurusan,
      'semester': semester,
    };
  }

  Mahasiswa copyWith({
    int? id,
    String? nim,
    String? nama,
    String? jurusan,
    int? semester,
  }) {
    return Mahasiswa(
      id: id ?? this.id,
      nim: nim ?? this.nim,
      nama: nama ?? this.nama,
      jurusan: jurusan ?? this.jurusan,
      semester: semester ?? this.semester,
    );
  }

  @override
  String toString() =>
      'Mahasiswa(id: $id, nim: $nim, nama: $nama, jurusan: $jurusan, semester: $semester)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Mahasiswa &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nim == other.nim &&
          nama == other.nama &&
          jurusan == other.jurusan &&
          semester == other.semester;

  @override
  int get hashCode => Object.hash(id, nim, nama, jurusan, semester);
}

/// Catatan aktivitas HTTP untuk ditampilkan pada HTTP Inspector di dalam aplikasi.
class HttpLogEntry {
  final String method;
  final String url;
  final int statusCode;
  final int durationMs;
  final DateTime timestamp;
  final String previewBody;
  final bool isError;

  const HttpLogEntry({
    required this.method,
    required this.url,
    required this.statusCode,
    required this.durationMs,
    required this.timestamp,
    required this.previewBody,
    this.isError = false,
  });
}
