import 'package:flutter/material.dart';
import '../models/indicador_momento.dart';

class AuditoriaController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  String _establecimiento = 'Hospital Regional del Cusco';
  String _servicioUpss = 'Medicina General';

  final List<IndicadorMomento> _indicadores = [
    const IndicadorMomento(
      numero: 1,
      nombreMomento: '1. Antes de tocar al paciente',
      descripcion: 'Protege al paciente de gérmenes dañinos en las manos.',
      cumplidos: 18,
      totalObservaciones: 20,
    ),
    const IndicadorMomento(
      numero: 2,
      nombreMomento: '2. Antes de realizar tarea limpia/aséptica',
      descripcion: 'Evita que gérmenes ingresen al cuerpo del paciente.',
      cumplidos: 15,
      totalObservaciones: 20,
    ),
    const IndicadorMomento(
      numero: 3,
      nombreMomento: '3. Después del riesgo de exposición a líquidos',
      descripcion: 'Protege al personal y entorno tras contacto con fluidos.',
      cumplidos: 19,
      totalObservaciones: 20,
    ),
    const IndicadorMomento(
      numero: 4,
      nombreMomento: '4. Después de tocar al paciente',
      descripcion: 'Protege al personal y el entorno sanitario inmediato.',
      cumplidos: 16,
      totalObservaciones: 20,
    ),
    const IndicadorMomento(
      numero: 5,
      nombreMomento: '5. Después del contacto con el entorno del paciente',
      descripcion: 'Previene la transmisión cruzada en superficies clínicas.',
      cumplidos: 14,
      totalObservaciones: 20,
    ),
  ];

  final List<RegistroAuditoria> _historial = [];

  ThemeMode get themeMode => _themeMode;
  String get establecimiento => _establecimiento;
  String get servicioUpss => _servicioUpss;
  List<IndicadorMomento> get indicadores => List.unmodifiable(_indicadores);
  List<RegistroAuditoria> get historial => List.unmodifiable(_historial);

  int get totalObservaciones =>
      _indicadores.fold(0, (sum, item) => sum + item.totalObservaciones);

  int get totalCumplidos =>
      _indicadores.fold(0, (sum, item) => sum + item.cumplidos);

  int get porcentajeGlobal {
    if (totalObservaciones == 0) return 0;
    return ((totalCumplidos / totalObservaciones) * 100).round();
  }

  void alternarTema() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void actualizarServicio({
    required String establecimiento,
    required String servicioUpss,
  }) {
    _establecimiento = establecimiento;
    _servicioUpss = servicioUpss;
    notifyListeners();
  }

  void agregarObservacion({
    required int indiceMomento,
    required String grupoOcupacional,
    required String accionRealizada,
    required bool cumplio,
  }) {
    final actual = _indicadores[indiceMomento];
    _indicadores[indiceMomento] = actual.registrarObservacion(cumplio: cumplio);

    _historial.insert(
      0,
      RegistroAuditoria(
        establecimiento: _establecimiento,
        servicioUpss: _servicioUpss,
        grupoOcupacional: grupoOcupacional,
        momento: actual.nombreMomento,
        cumplio: cumplio,
        accionRealizada: accionRealizada,
        fecha: DateTime.now(),
      ),
    );
    notifyListeners();
  }
}
