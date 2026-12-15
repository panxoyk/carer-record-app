import 'dart:convert';
import 'dart:io';

import '../domain/fhir_demo_repository.dart';

/// HTTP adapter for inspecting the local synthetic FHIR R4 server in debug
/// builds. No write operation or clinical-record mapping is exposed here.
class HapiFhirDemoRepository implements FhirDemoRepository {
  HapiFhirDemoRepository({required Uri baseUri, HttpClient? client})
    : baseUri = _normalizeBaseUri(baseUri),
      _client = client,
      _ownsClient = client == null;

  static final RegExp _syntheticPatientId = RegExp(
    r'^a1000000-0000-4000-8000-000000\d{6}$',
  );

  final Uri baseUri;
  final HttpClient? _client;
  final bool _ownsClient;

  @override
  Future<FhirDemoSnapshot> fetch() async {
    final http = _client ?? HttpClient();
    try {
      final capability = await _getJson(http, 'metadata');
      if (capability['resourceType'] != 'CapabilityStatement') {
        throw const FormatException('Unexpected FHIR metadata resource.');
      }
      final fhirVersion = capability['fhirVersion'];
      if (fhirVersion is! String || !fhirVersion.startsWith('4.0.')) {
        throw const FormatException('The local server is not FHIR R4.');
      }

      final bundle = await _getJson(http, 'Patient?_count=20');
      if (bundle['resourceType'] != 'Bundle' || bundle['type'] != 'searchset') {
        throw const FormatException('Unexpected FHIR search response.');
      }
      final entries = bundle['entry'];
      if (entries is! List<Object?>) {
        throw const FormatException('FHIR search response has no entries.');
      }

      final patients = <FhirDemoPatient>[];
      for (final entry in entries) {
        if (entry is! Map<Object?, Object?> ||
            entry['resource'] is! Map<Object?, Object?>) {
          throw const FormatException('Invalid FHIR Bundle entry.');
        }
        final resource = Map<String, Object?>.from(
          entry['resource']! as Map<Object?, Object?>,
        );
        if (resource['resourceType'] != 'Patient') {
          throw const FormatException(
            'Search returned a non-Patient resource.',
          );
        }
        final id = resource['id'];
        if (id is! String || !_syntheticPatientId.hasMatch(id)) {
          throw const FormatException(
            'The local demo returned a patient outside its synthetic fixture.',
          );
        }
        patients.add(
          FhirDemoPatient(id: id, displayName: _displayName(resource)),
        );
      }

      return FhirDemoSnapshot(
        fhirVersion: fhirVersion,
        patients: List.unmodifiable(patients),
      );
    } finally {
      if (_ownsClient) http.close(force: true);
    }
  }

  Future<Map<String, Object?>> _getJson(HttpClient client, String path) async {
    final uri = baseUri.resolve(path);
    final request = await client
        .getUrl(uri)
        .timeout(const Duration(seconds: 8));
    request.followRedirects = false;
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/fhir+json; fhirVersion=4.0',
    );
    final response = await request.close().timeout(const Duration(seconds: 8));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('FHIR endpoint returned ${response.statusCode}.');
    }
    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 8));
    final decoded = jsonDecode(body);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('FHIR response must be a JSON object.');
    }
    return Map<String, Object?>.from(decoded);
  }

  static Uri _normalizeBaseUri(Uri uri) {
    const loopbackHosts = {'127.0.0.1', 'localhost', '::1'};
    if (uri.scheme != 'http' ||
        !loopbackHosts.contains(uri.host) ||
        uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty) {
      throw ArgumentError.value(
        uri,
        'baseUri',
        'The synthetic HAPI viewer only permits a local HTTP endpoint.',
      );
    }
    final path = uri.path.endsWith('/') ? uri.path : '${uri.path}/';
    return uri.replace(path: path);
  }

  static String _displayName(Map<String, Object?> resource) {
    final names = resource['name'];
    if (names is List<Object?>) {
      for (final value in names) {
        if (value is! Map<Object?, Object?>) continue;
        final text = value['text'];
        if (text is String && text.trim().isNotEmpty) return text.trim();
        final given = value['given'];
        final family = value['family'];
        final parts = <String>[
          if (given is List<Object?>)
            ...given.whereType<String>().where(
              (part) => part.trim().isNotEmpty,
            ),
          if (family is String && family.trim().isNotEmpty) family.trim(),
        ];
        if (parts.isNotEmpty) return parts.join(' ');
      }
    }
    return 'Paciente sintético';
  }
}
