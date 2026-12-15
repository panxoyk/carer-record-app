import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hapi_fhir_demo_repository.dart';
import '../domain/fhir_demo_repository.dart';

const hapiFhirDemoBaseUrl = String.fromEnvironment(
  'HAPI_FHIR_BASE_URL',
  defaultValue: 'http://127.0.0.1:8080/fhir/',
);

final fhirDemoDiagnosticsEnabledProvider = Provider<bool>((ref) => kDebugMode);

final fhirDemoRepositoryProvider = Provider<FhirDemoRepository>(
  (ref) => HapiFhirDemoRepository(baseUri: Uri.parse(hapiFhirDemoBaseUrl)),
);

final fhirDemoSnapshotProvider = FutureProvider.autoDispose<FhirDemoSnapshot>(
  (ref) => ref.watch(fhirDemoRepositoryProvider).fetch(),
);
