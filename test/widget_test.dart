import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  testWidgets('Home menampilkan identitas pemilik portfolio', (tester) async {
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    expect(find.text('2506593891'), findsOneWidget);
    expect(find.text('Muhammad Ilhami Yasya'), findsOneWidget);
    expect(find.text('PBP D'), findsOneWidget);
  });

  testWidgets('Tambah Education meminta login terlebih dahulu', (tester) async {
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    await tester.tap(find.text('Tambah Education'));
    await tester.pumpAndSettle();

    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Education Form'), findsNothing);
  });

  testWidgets('Login memvalidasi username dan password kosong', (tester) async {
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Username tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Password tidak boleh kosong!'), findsOneWidget);
  });

  testWidgets('Tambah Experience tetap membuka form lokal', (tester) async {
    await tester.pumpWidget(MyApp(apiClient: ApiClient()));

    final card = find.text('Tambah Experience');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.text('Experience Form'), findsOneWidget);
  });

  testWidgets(
    'Daftar Education publik membuka Detail Screen dengan seluruh field',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'id': 'edu-101',
              'school': 'Universitas Indonesia',
              'degree': 'S1 Ilmu Komputer',
              'start_year': '2025',
              'end_year': '2029',
              'description': 'Belajar pengembangan aplikasi',
              'is_active': true,
              'star_count': 4,
              'is_starred': true,
              'starred_by_names': 'ilham, rina',
            },
          ]),
          200,
        );
      });

      await tester.pumpWidget(
        MyApp(
          apiClient: ApiClient(
            client: mockClient,
            baseUrl: 'http://example.com',
          ),
        ),
      );

      await tester.tap(find.text('Lihat Education'));
      await tester.pumpAndSettle();

      expect(find.text('Universitas Indonesia'), findsOneWidget);

      await tester.tap(find.text('Universitas Indonesia'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Education'), findsOneWidget);
      expect(find.text('ID: edu-101'), findsOneWidget);
      expect(find.text('Gelar / Jurusan: S1 Ilmu Komputer'), findsOneWidget);
      expect(find.text('Periode: 2025 - 2029'), findsOneWidget);
      expect(find.text('Status: Masih menempuh pendidikan'), findsOneWidget);
      expect(
        find.text('Deskripsi: Belajar pengembangan aplikasi'),
        findsOneWidget,
      );
      expect(find.text('Jumlah Star: 4'), findsOneWidget);
      expect(find.text('Status Star: Sudah diberi star'), findsOneWidget);
      expect(find.text('Diberi Star Oleh: ilham, rina'), findsOneWidget);
    },
  );

  testWidgets(
    'POST Education dengan respons 401 menghapus sesi dan meminta login ulang',
    (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/') {
          return http.Response(jsonEncode({'token': 'revoked-token'}), 200);
        }
        if (request.url.path == '/api/v1/educations/' &&
            request.method == 'POST') {
          return http.Response('{"detail":"Invalid token."}', 401);
        }
        if (request.url.path == '/api/v1/auth/logout/') {
          return http.Response('{"detail":"Invalid token."}', 401);
        }
        return http.Response('Not found', 404);
      });

      await tester.pumpWidget(
        MyApp(
          apiClient: ApiClient(
            client: mockClient,
            baseUrl: 'http://example.com',
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Education'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'ilham');
      await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Education Form'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Universitas Indonesia',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'S1 Ilmu Komputer',
      );
      await tester.enterText(find.byType(TextFormField).at(2), '2025');
      await tester.enterText(find.byType(TextFormField).at(3), '2029');

      final saveButton = find.widgetWithText(ElevatedButton, 'Save');
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Sesi lokal diakhiri. Silakan login kembali.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    },
  );
}
