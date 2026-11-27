import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manos_seguras/features/auditoria/bloc/observaciones_bloc.dart';
import 'package:manos_seguras/features/auditoria/data/observaciones_repository.dart';
import 'package:manos_seguras/models/indicador_momento.dart';

void main() {
  group('ObservacionesBloc', () {
    late ObservacionesMemoriaRepository repository;

    setUp(() {
      repository = ObservacionesMemoriaRepository();
    });

    tearDown(() async {
      await repository.dispose();
    });

    final sampleRegistro = RegistroAuditoria(
      establecimiento: 'Hospital Regional del Cusco',
      servicioUpss: 'Medicina General',
      grupoOcupacional: 'Médico',
      momento: '1. Antes de tocar al paciente',
      cumplio: true,
      accionRealizada: 'Fricción con alcohol gel',
      fecha: DateTime(2026, 11, 27, 10, 0),
    );

    blocTest<ObservacionesBloc, ObservacionesState>(
      'emite cargando y luego vacio al suscribirse sin registros',
      build: () => ObservacionesBloc(repository),
      act: (bloc) => bloc.add(const ObservacionesSuscrita()),
      expect: () => [
        isA<ObservacionesState>().having(
          (s) => s.status,
          'status',
          ObservacionesStatus.cargando,
        ),
        isA<ObservacionesState>().having(
          (s) => s.status,
          'status',
          ObservacionesStatus.vacio,
        ),
      ],
    );

    blocTest<ObservacionesBloc, ObservacionesState>(
      'emite listo con 1 registro al crear una observacion',
      build: () => ObservacionesBloc(repository),
      act: (bloc) async {
        bloc.add(const ObservacionesSuscrita());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          ObservacionCreada(
            observacion: sampleRegistro,
            numeroMomento: 1,
          ),
        );
      },
      expect: () => [
        isA<ObservacionesState>().having(
          (s) => s.status,
          'status',
          ObservacionesStatus.cargando,
        ),
        isA<ObservacionesState>().having(
          (s) => s.status,
          'status',
          ObservacionesStatus.vacio,
        ),
        isA<ObservacionesState>()
            .having((s) => s.status, 'status', ObservacionesStatus.listo)
            .having((s) => s.items.length, 'items.length', 1),
      ],
    );
  });
}