import 'package:carer_record_app/domains/fhir_demo/domain/fhir_demo_repository.dart';
import 'package:carer_record_app/domains/fhir_demo/presentation/hapi_demo_providers.dart';
import 'package:carer_record_app/domains/fhir_demo/presentation/hapi_demo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('labels synthetic Patients as a read-only demo, outside CRA', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fhirDemoRepositoryProvider.overrideWithValue(
            _FakeFhirDemoRepository(),
          ),
        ],
        child: const MaterialApp(home: HapiDemoScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HAPI FHIR · demo sintética'), findsOneWidget);
    expect(find.text('FHIR 4.0.1'), findsOneWidget);
    expect(
      find.text('Solo lectura · datos sintéticos · no se importan a CRA.'),
      findsOneWidget,
    );
    expect(find.text('Mercedes Alvarado'), findsOneWidget);
    expect(
      find.textContaining(
        'FHIR Patient · a1000000-0000-4000-8000-000000000001',
      ),
      findsOneWidget,
    );
  });
}

class _FakeFhirDemoRepository implements FhirDemoRepository {
  @override
  Future<FhirDemoSnapshot> fetch() async => const FhirDemoSnapshot(
    fhirVersion: '4.0.1',
    patients: [
      FhirDemoPatient(
        id: 'a1000000-0000-4000-8000-000000000001',
        displayName: 'Mercedes Alvarado',
      ),
    ],
  );
}
