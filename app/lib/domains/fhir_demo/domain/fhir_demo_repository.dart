/// Read-only inspection contract for the local, synthetic HAPI demo.
///
/// This is deliberately separate from CRA's patient and clinical-event domain:
/// it neither imports nor associates FHIR resources with clinical records.
abstract interface class FhirDemoRepository {
  Future<FhirDemoSnapshot> fetch();
}

class FhirDemoSnapshot {
  const FhirDemoSnapshot({required this.fhirVersion, required this.patients});

  final String fhirVersion;
  final List<FhirDemoPatient> patients;
}

class FhirDemoPatient {
  const FhirDemoPatient({required this.id, required this.displayName});

  final String id;
  final String displayName;
}
