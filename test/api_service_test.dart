import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/models/post.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  group('ApiService CRUD Operations', () {
    test(
      'fetchMahasiswa returns List<Mahasiswa> on HTTP 200 and logs request',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/mahasigma');
          return http.Response(
            jsonEncode([
              {
                'id': '1',
                'nim': '202401001',
                'nama': 'Budi Santoso',
                'jurusan': 'Teknik Informatika',
                'semester': 5,
              },
              {
                'id': '2',
                'nim': '202401002',
                'nama': 'Siti Rahma',
                'jurusan': 'Sistem Informasi',
                'semester': 3,
              },
            ]),
            200,
          );
        });

        final api = ApiService(client: mockClient, useBackgroundIsolate: false);
        final list = await api.fetchMahasiswa();

        expect(list, hasLength(2));
        expect(list.first.nama, 'Budi Santoso');
        expect(api.logs, hasLength(1));
        expect(api.logs.first.method, 'GET');
        expect(api.logs.first.statusCode, 200);
      },
    );

    test('fetchMahasiswa throws ApiException on HTTP 500', () async {
      final mockClient = MockClient(
        (_) async => http.Response('Internal Server Error', 500),
      );
      final api = ApiService(client: mockClient, useBackgroundIsolate: false);

      expect(
        () => api.fetchMahasiswa(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test(
      'createMahasiswa sends POST payload and parses HTTP 201 response',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/mahasigma');
          final sent = jsonDecode(request.body) as Map<String, dynamic>;
          expect(sent['nim'], '202401099');
          expect(sent['nama'], 'Mahasiswa Baru');
          return http.Response(
            jsonEncode({
              'id': '101',
              'nim': sent['nim'],
              'nama': sent['nama'],
              'jurusan': sent['jurusan'],
              'semester': sent['semester'],
            }),
            201,
          );
        });

        final api = ApiService(client: mockClient, useBackgroundIsolate: false);
        final created = await api.createMahasiswa(
          nim: '202401099',
          nama: 'Mahasiswa Baru',
          jurusan: 'Teknik Informatika',
          semester: 2,
        );

        expect(created.id, 101);
        expect(created.nama, 'Mahasiswa Baru');
        expect(api.logs.first.statusCode, 201);
      },
    );

    test('updateMahasiswa sends PUT request and returns updated Mahasiswa', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/mahasigma/5');
        return http.Response(request.body, 200);
      });

      final api = ApiService(client: mockClient, useBackgroundIsolate: false);
      const target = Mahasiswa(
        id: 5,
        nim: '202401005',
        nama: 'Budi Updated',
        jurusan: 'Ilmu Komputer',
        semester: 6,
      );
      final updated = await api.updateMahasiswa(target);

      expect(updated, equals(target));
      expect(api.logs.first.method, 'PUT');
    });

    test('deleteMahasiswa succeeds on HTTP 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/mahasigma/5');
        return http.Response('{}', 200);
      });

      final api = ApiService(client: mockClient, useBackgroundIsolate: false);
      await api.deleteMahasiswa(5);

      expect(api.logs.first.method, 'DELETE');
      expect(api.logs.first.statusCode, 200);
    });
  });
}
