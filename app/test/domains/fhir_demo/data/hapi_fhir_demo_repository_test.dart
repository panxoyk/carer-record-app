import 'dart:convert';
import 'dart:io';

import 'package:carer_record_app/domains/fhir_demo/data/hapi_fhir_demo_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late List<String> paths;

  setUp(() async {
    paths = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      paths.add(request.uri.path);
      expect(
        request.headers.value(HttpHeaders.acceptHeader),
        contains('application/fhir+json'),
      );
      request.response.headers.contentType = ContentType.json;
      if (request.uri.path.endsWith('/metadata')) {
        request.response.write(
          jsonEncode({
            'resourceType': 'CapabilityStatement',
            'fhirVersion': '4.0.1',
          }),
        );
      } else {
        final id =
            request.uri.queryParameters['patientId'] ??
            'a1000000-0000-4000-8000-000000000001';
        request.response.write(
          jsonEncode({
            'resourceType': 'Bundle',
            'type': 'searchset',
            'entry': [
              {
                'resource': {
                  'resourceType': 'Patient',
                  'id': id,
                  'name': [
                    {
                      'given': ['Mercedes'],
                      'family': 'Alvarado',
                    },
                  ],
                },
              },
            ],
          }),
        );
      }
      await request.response.close();
    });
  });

  tearDown(() async => server.close(force: true));

  test(
    'reads R4 metadata and only the known synthetic Patient fixture',
    () async {
      final repository = HapiFhirDemoRepository(
        baseUri: Uri.parse('http://127.0.0.1:${server.port}/fhir'),
      );

      final result = await repository.fetch();

      expect(result.fhirVersion, '4.0.1');
      expect(result.patients, hasLength(1));
      expect(result.patients.single.id, 'a1000000-0000-4000-8000-000000000001');
      expect(result.patients.single.displayName, 'Mercedes Alvarado');
      expect(paths, ['/fhir/metadata', '/fhir/Patient']);
    },
  );

  test('rejects patients outside the declared synthetic fixture', () async {
    server.close(force: true);
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode(
          request.uri.path.endsWith('/metadata')
              ? {'resourceType': 'CapabilityStatement', 'fhirVersion': '4.0.1'}
              : {
                  'resourceType': 'Bundle',
                  'type': 'searchset',
                  'entry': [
                    {
                      'resource': {
                        'resourceType': 'Patient',
                        'id': 'patient-real-1',
                      },
                    },
                  ],
                },
        ),
      );
      await request.response.close();
    });
    final repository = HapiFhirDemoRepository(
      baseUri: Uri.parse('http://127.0.0.1:${server.port}/fhir'),
    );

    await expectLater(repository.fetch(), throwsFormatException);
  });

  test('refuses a non-loopback HAPI endpoint', () {
    expect(
      () => HapiFhirDemoRepository(
        baseUri: Uri.parse('http://hapi.example.test/fhir'),
      ),
      throwsArgumentError,
    );
  });
}
