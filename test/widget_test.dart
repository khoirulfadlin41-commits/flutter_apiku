import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/main.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  testWidgets('RestfulApiLabApp loads and renders mahasiswa from MockClient', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode([
          {
            'id': '1',
            'nim': '202401001',
            'nama': 'Budi Santoso',
            'jurusan': 'Teknik Informatika',
            'semester': 5,
          },
        ]),
        200,
      );
    });

    final api = ApiService(client: mockClient, useBackgroundIsolate: false);

    await tester.pumpWidget(RestfulApiLabApp(apiService: api));
    await tester.pumpAndSettle();

    expect(find.text('RESTful API Lab'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Teknik Informatika • Semester 5'), findsOneWidget);
    expect(find.text('Tambah Mahasiswa'), findsOneWidget);
    expect(find.byIcon(Icons.terminal), findsOneWidget);
  });
}
