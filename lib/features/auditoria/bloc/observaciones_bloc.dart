import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../models/indicador_momento.dart';
import '../data/observacion_dto.dart';
import '../data/observaciones_repository.dart';

sealed class ObservacionesEvent {
  const ObservacionesEvent();
}

final class ObservacionesSuscrita extends ObservacionesEvent {
  const ObservacionesSuscrita();
}

final class _ObservacionesActualizadas extends ObservacionesEvent {
  final List<ObservacionDto> items;
  const _ObservacionesActualizadas(this.items);
}

final class _ObservacionesStreamError extends ObservacionesEvent {
  final String mensaje;
  const _ObservacionesStreamError(this.mensaje);
}

final class ObservacionCreada extends ObservacionesEvent {
  final RegistroAuditoria observacion;
  final int numeroMomento;
  const ObservacionCreada({
    required this.observacion,
    required this.numeroMomento,
  });
}

final class ObservacionActualizada extends ObservacionesEvent {
  final String id;
  final RegistroAuditoria observacion;
  final int numeroMomento;
  const ObservacionActualizada({
    required this.id,
    required this.observacion,
    required this.numeroMomento,
  });
}

final class ObservacionEliminada extends ObservacionesEvent {
  final String id;
  const ObservacionEliminada(this.id);
}

enum ObservacionesStatus { inicial, cargando, vacio, listo, error }

class ObservacionesState {
  final ObservacionesStatus status;
  final List<ObservacionDto> items;
  final String? mensajeError;

  const ObservacionesState({
    this.status = ObservacionesStatus.inicial,
    this.items = const [],
    this.mensajeError,
  });

  ObservacionesState copyWith({
    ObservacionesStatus? status,
    List<ObservacionDto>? items,
    String? mensajeError,
  }) {
    return ObservacionesState(
      status: status ?? this.status,
      items: items ?? this.items,
      mensajeError: mensajeError,
    );
  }
}

class ObservacionesBloc extends Bloc<ObservacionesEvent, ObservacionesState> {
  final ObservacionesRepository _repository;
  StreamSubscription<List<ObservacionDto>>? _sub;

  ObservacionesBloc(this._repository) : super(const ObservacionesState()) {
    on<ObservacionesSuscrita>(_onSuscrita);
    on<_ObservacionesActualizadas>(_onActualizadas);
    on<_ObservacionesStreamError>(_onStreamError);
    on<ObservacionCreada>(_onCreada);
    on<ObservacionActualizada>(_onActualizada);
    on<ObservacionEliminada>(_onEliminada);
  }

  Future<void> _onSuscrita(
    ObservacionesSuscrita event,
    Emitter<ObservacionesState> emit,
  ) async {
    emit(state.copyWith(status: ObservacionesStatus.cargando, mensajeError: null));
    await _sub?.cancel();
    _sub = _repository.watch().listen(
      (items) => add(_ObservacionesActualizadas(items)),
      onError: (Object err) => add(_ObservacionesStreamError(err.toString())),
    );
  }

  void _onActualizadas(
    _ObservacionesActualizadas event,
    Emitter<ObservacionesState> emit,
  ) {
    if (event.items.isEmpty) {
      emit(state.copyWith(
        status: ObservacionesStatus.vacio,
        items: const [],
        mensajeError: null,
      ));
    } else {
      emit(state.copyWith(
        status: ObservacionesStatus.listo,
        items: event.items,
        mensajeError: null,
      ));
    }
  }

  void _onStreamError(
    _ObservacionesStreamError event,
    Emitter<ObservacionesState> emit,
  ) {
    emit(state.copyWith(
      status: ObservacionesStatus.error,
      mensajeError: event.mensaje,
    ));
  }

  Future<void> _onCreada(
    ObservacionCreada event,
    Emitter<ObservacionesState> emit,
  ) async {
    try {
      await _repository.crear(
        observacion: event.observacion,
        numeroMomento: event.numeroMomento,
      );
    } catch (e) {
      emit(state.copyWith(
        status: ObservacionesStatus.error,
        mensajeError: e.toString(),
      ));
    }
  }

  Future<void> _onActualizada(
    ObservacionActualizada event,
    Emitter<ObservacionesState> emit,
  ) async {
    try {
      await _repository.actualizar(
        id: event.id,
        observacion: event.observacion,
        numeroMomento: event.numeroMomento,
      );
    } catch (e) {
      emit(state.copyWith(
        status: ObservacionesStatus.error,
        mensajeError: e.toString(),
      ));
    }
  }

  Future<void> _onEliminada(
    ObservacionEliminada event,
    Emitter<ObservacionesState> emit,
  ) async {
    try {
      await _repository.eliminar(event.id);
    } catch (e) {
      emit(state.copyWith(
        status: ObservacionesStatus.error,
        mensajeError: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}