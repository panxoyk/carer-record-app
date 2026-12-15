import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/clinical_design_system.dart';
import '../../../core/design_system/clinical_page_title.dart';
import '../domain/fhir_demo_repository.dart';
import 'hapi_demo_providers.dart';

class HapiDemoScreen extends ConsumerWidget {
  const HapiDemoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(fhirDemoSnapshotProvider);
    return Scaffold(
      backgroundColor: ClinicalColors.canvas,
      appBar: clinicalBackAppBar(
        context,
        title: 'HAPI FHIR · demo sintética',
        fallbackLocation: '/settings',
        tooltip: 'Volver a Ajustes',
        actions: [
          IconButton(
            tooltip: 'Actualizar datos sintéticos',
            onPressed: () => ref.invalidate(fhirDemoSnapshotProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: snapshot.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => _Unavailable(
            onRetry: () {
              ref.invalidate(fhirDemoSnapshotProvider);
            },
          ),
          data: (data) => _PatientList(snapshot: data),
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.portable_wifi_off, size: 40),
          const SizedBox(height: 16),
          const Text(
            'No se pudo conectar con HAPI local. Inicia el servidor y, para el teléfono, ejecuta adb reverse tcp:8080 tcp:8080.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}

class _PatientList extends StatelessWidget {
  const _PatientList({required this.snapshot});

  final FhirDemoSnapshot snapshot;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(ClinicalSpacing.page),
    children: [
      ClinicalContentCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FHIR ${snapshot.fhirVersion}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: ClinicalSpacing.compact),
            const Text(
              'Solo lectura · datos sintéticos · no se importan a CRA.',
            ),
            const SizedBox(height: ClinicalSpacing.compact),
            Text('Pacientes recibidos: ${snapshot.patients.length}'),
          ],
        ),
      ),
      const SizedBox(height: ClinicalSpacing.section),
      for (final patient in snapshot.patients) ...[
        ClinicalContentCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(patient.displayName),
            subtitle: Text('FHIR Patient · ${patient.id}'),
          ),
        ),
        const SizedBox(height: ClinicalSpacing.item),
      ],
    ],
  );
}
