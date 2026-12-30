import 'package:flutter_test/flutter_test.dart';
import 'package:restful_api_lab/models/post.dart';

void main() {
  group('Mahasiswa JSON Serialization', () {
    test('fromJson parses valid JSON map accurately', () {
      final json = {
        'id': '1',
        'nim': '202401001',
        'nama': 'Budi Santoso',
        'jurusan': 'Teknik Informatika',
        'semester': 5,
      };

      final mahasiswa = Mahasiswa.fromJson(json);

      expect(mahasiswa.id, 1);
      expect(mahasiswa.nim, '202401001');
      expect(mahasiswa.nama, 'Budi Santoso');
      expect(mahasiswa.jurusan, 'Teknik Informatika');
      expect(mahasiswa.semester, 5);
    });

    test('fromJson handles string semester safely', () {
      final json = {
        'id': 2,
        'nim': '202401002',
        'nama': 'Siti Rahma',
        'jurusan': 'Sistem Informasi',
        'semester': '3',
      };

      final mahasiswa = Mahasiswa.fromJson(json);

      expect(mahasiswa.id, 2);
      expect(mahasiswa.semester, 3);
    });

    test('toJson serializes Mahasiswa back to expected JSON map', () {
      const mahasiswa = Mahasiswa(
        id: 10,
        nim: '202401010',
        nama: 'Andi Wijaya',
        jurusan: 'Ilmu Komputer',
        semester: 4,
      );

      expect(mahasiswa.toJson(), {
        'id': 10,
        'nim': '202401010',
        'nama': 'Andi Wijaya',
        'jurusan': 'Ilmu Komputer',
        'semester': 4,
      });
    });

    test('copyWith updates only specified fields', () {
      const original = Mahasiswa(
        id: 1,
        nim: '202401001',
        nama: 'Nama Lama',
        jurusan: 'Teknik Informatika',
        semester: 3,
      );
      final updated = original.copyWith(nama: 'Nama Baru', semester: 4);

      expect(updated.id, 1);
      expect(updated.nim, '202401001');
      expect(updated.nama, 'Nama Baru');
      expect(updated.jurusan, 'Teknik Informatika');
      expect(updated.semester, 4);
    });
  });
}
