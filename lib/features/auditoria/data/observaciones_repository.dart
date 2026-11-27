import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/indicador_momento.dart';
import 'observacion_dto.dart';

abstract interface class ObservacionesRepository {
  Stream<List<ObservacionDto>> watch();
  Future<List<ObservacionDto>> listar();
  Future<void> crear({
    required RegistroAuditoria observacion,
    required int numeroMomento,
  });
  Future<void> actualizar({
    required String id,
    required RegistroAuditoria observacion,
    required int numeroMomento,
  });
  Future<void> eliminar(String id);
}

class ObservacionesMemoriaRepository implements ObservacionesRepository {
  final List<ObservacionDto> _items = [];
  final StreamController<List<ObservacionDto>> _controller =
      StreamController<List<ObservacionDto>>.broadcast();
  int _contador = 1;

  List<ObservacionDto> _copiaOrdenada() {
    final copia = List<ObservacionDto>.from(_items)
      ..sort((a, b) => b.fechaHora.compareTo(a.fechaHora));
    return List.unmodifiable(copia);
  }

  void _emitir() {
    if (!_controller.isClosed) {
      _controller.add(_copiaOrdenada());
    }
  }

  @override
  Stream<List<ObservacionDto>> watch() async* {
    yield _copiaOrdenada();
    yield* _controller.stream;
  }

  @override
  Future<List<ObservacionDto>> listar() async => _copiaOrdenada();

  @override
  Future<void> crear({
    required RegistroAuditoria observacion,
    required int numeroMomento,
  }) async {
    final id = 'obs_${_contador++}';
    final dto = ObservacionDto.desdeEntidad(
      observacion,
      id: id,
      numeroMomento: numeroMomento,
    );
    _items.add(dto);
    _emitir();
  }

  @override
  Future<void> actualizar({
    required String id,
    required RegistroAuditoria observacion,
    required int numeroMomento,
  }) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _items[index] = ObservacionDto.desdeEntidad(
      observacion,
      id: id,
      numeroMomento: numeroMomento,
    );
    _emitir();
  }

  @override
  Future<void> eliminar(String id) async {
    _items.removeWhere((e) => e.id == id);
    _emitir();
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

class ObservacionesFirestoreRepository implements ObservacionesRepository {
  final FirebaseFirestore _firestore;
  final String _uid;

  ObservacionesFirestoreRepository(this._firestore, this._uid);

  CollectionReference get _coleccion =>
      _firestore.collection('usuarios').doc(_uid).collection('observaciones');

  @override
  Stream<List<ObservacionDto>> watch() {
    return _coleccion
        .orderBy('fechaHora', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ObservacionDto.desdeDocumento).toList());
  }

  @override
  Future<List<ObservacionDto>> listar() async {
    final snap = await _coleccion.orderBy('fechaHora', descending: true).get();
    return snap.docs.map(ObservacionDto.desdeDocumento).toList();
  }

  @override
  Future<void> crear({
    required RegistroAuditoria observacion,
    required int numeroMomento,
  }) async {
    final dto = ObservacionDto.desdeEntidad(
      observacion,
      numeroMomento: numeroMomento,
    );
    await _coleccion.add(dto.aMapaParaCrear());
  }

  @override
  Future<void> actualizar({
    required String id,
    required RegistroAuditoria observacion,
    required int numeroMomento,
  }) async {
    final dto = ObservacionDto.desdeEntidad(
      observacion,
      id: id,
      numeroMomento: numeroMomento,
    );
    await _coleccion.doc(id).update(dto.aMapaParaActualizar());
  }

  @override
  Future<void> eliminar(String id) async {
    await _coleccion.doc(id).delete();
  }
}