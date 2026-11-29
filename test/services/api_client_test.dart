import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  group('Education model JSON serialization', () {
    test(
      'fromJson membaca field snake_case dan field hasil perhitungan server',
      () {
        final json = <String, dynamic>{
          'id': 'edu-uuid-1',
          'school': 'Universitas Indonesia',
          'degree': 'S1 Ilmu Komputer',
          'start_year': '2025',
          'end_year': '2029',
          'description': 'Fasilkom UI',
          'is_active': true,
          'star_count': 3,
          'is_starred': true,
          'starred_by_names': 'ilham, budi, sari',
        };

        final education = Education.fromJson(json);

        expect(education.id, 'edu-uuid-1');
        expect(education.school, 'Universitas Indonesia');
        expect(education.degree, 'S1 Ilmu Komputer');
        expect(education.startYear, '2025');
        expect(education.endYear, '2029');
        expect(education.description, 'Fasilkom UI');
        expect(education.isActive, isTrue);
        expect(education.starCount, 3);
        expect(education.isStarred, isTrue);
        expect(education.starredByNames, 'ilham, budi, sari');
      },
    );

    test(
      'fromJson memakai nilai default saat field opsional bernilai null',
      () {
        final json = <String, dynamic>{
          'school': 'SMA Negeri 1',
          'degree': 'MIPA',
          'start_year': '2022',
          'end_year': '2025',
          'description': null,
        };

        final education = Education.fromJson(json);

        expect(education.id, isNull);
        expect(education.description, '');
        expect(education.isActive, isTrue);
        expect(education.starCount, 0);
        expect(education.isStarred, isFalse);
        expect(education.starredByNames, '');
      },
    );

    test(
      'toJson menghasilkan snake_case dan mengecualikan field milik server',
      () {
        const education = Education(
          id: 'edu-uuid-1',
          school: 'Universitas Indonesia',
          degree: 'S1 Ilmu Komputer',
          startYear: '2025',
          endYear: '2029',
          description: 'Fasilkom UI',
          isActive: true,
          starCount: 5,
          isStarred: true,
          starredByNames: 'ilham',
        );

        final payload = education.toJson();

        expect(payload, <String, dynamic>{
          'school': 'Universitas Indonesia',
          'degree': 'S1 Ilmu Komputer',
          'start_year': '2025',
          'end_year': '2029',
          'description': 'Fasilkom UI',
          'is_active': true,
        });
        expect(payload.containsKey('id'), isFalse);
        expect(payload.containsKey('star_count'), isFalse);
        expect(payload.containsKey('is_starred'), isFalse);
        expect(payload.containsKey('starred_by_names'), isFalse);
      },
    );
  });

  group('ApiClient dengan MockClient', () {
    test(
      'getEducations mengurai daftar Education dari endpoint publik',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'GET');
          expect(
            request.url.toString(),
            'http://example.com/api/v1/educations/',
          );
          expect(request.headers.containsKey('Authorization'), isFalse);

          return http.Response(
            jsonEncode([
              {
                'id': 'uuid-123',
                'school': 'Universitas Indonesia',
                'degree': 'S1 Ilmu Komputer',
                'start_year': '2025',
                'end_year': '2029',
                'description': 'Kampus Depok',
                'is_active': true,
                'star_count': 2,
                'is_starred': false,
                'starred_by_names': 'andi, rina',
              },
            ]),
            200,
          );
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://example.com',
        );
        final educations = await apiClient.getEducations();

        expect(educations.length, 1);
        expect(educations.first.id, 'uuid-123');
        expect(educations.first.starCount, 2);
        expect(educations.first.starredByNames, 'andi, rina');
      },
    );

    test(
      'createEducation mengirim Authorization Token dan body snake_case',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'POST');
          expect(
            request.url.toString(),
            'http://example.com/api/v1/educations/',
          );
          expect(request.headers['Authorization'], 'Token secret-token-123');

          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['school'], 'Universitas Indonesia');
          expect(body['start_year'], '2025');
          expect(body.containsKey('id'), isFalse);
          expect(body.containsKey('star_count'), isFalse);

          return http.Response(
            jsonEncode({
              'id': 'uuid-new',
              'school': 'Universitas Indonesia',
              'degree': 'S1 Ilmu Komputer',
              'start_year': '2025',
              'end_year': '2029',
              'description': '',
              'is_active': true,
              'star_count': 0,
              'is_starred': false,
              'starred_by_names': '',
            }),
            201,
          );
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://example.com',
        );
        final created = await apiClient.createEducation(
          const Education(
            school: 'Universitas Indonesia',
            degree: 'S1 Ilmu Komputer',
            startYear: '2025',
            endYear: '2029',
          ),
          token: 'secret-token-123',
        );

        expect(created.id, 'uuid-new');
        expect(created.school, 'Universitas Indonesia');
      },
    );

    test(
      'respons HTTP non-2xx melempar ApiException dengan statusCode tepat',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('{"detail":"Invalid token."}', 401);
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://example.com',
        );

        ApiException? caughtError;
        try {
          await apiClient.createEducation(
            const Education(
              school: 'Universitas Indonesia',
              degree: 'S1 Ilmu Komputer',
              startYear: '2025',
              endYear: '2029',
            ),
            token: 'expired-token',
          );
        } on ApiException catch (error) {
          caughtError = error;
        }

        expect(caughtError, isNotNull);
        expect(caughtError!.statusCode, 401);
      },
    );
  });
}
