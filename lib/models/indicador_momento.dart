class IndicadorMomento {
  final int numero;
  final String nombreMomento;
  final String descripcion;
  final int cumplidos;
  final int totalObservaciones;

  const IndicadorMomento({
    required this.numero,
    required this.nombreMomento,
    required this.descripcion,
    required this.cumplidos,
    required this.totalObservaciones,
  });

  int get porcentajeCumplimiento {
    if (totalObservaciones == 0) return 0;
    return ((cumplidos / totalObservaciones) * 100).round().clamp(0, 100);
  }

  IndicadorMomento registrarObservacion({required bool cumplio}) {
    return IndicadorMomento(
      numero: numero,
      nombreMomento: nombreMomento,
      descripcion: descripcion,
      cumplidos: cumplio ? cumplidos + 1 : cumplidos,
      totalObservaciones: totalObservaciones + 1,
    );
  }
}

class RegistroAuditoria {
  final String establecimiento;
  final String servicioUpss;
  final String grupoOcupacional;
  final String momento;
  final bool cumplio;
  final String accionRealizada;
  final DateTime fecha;

  const RegistroAuditoria({
    required this.establecimiento,
    required this.servicioUpss,
    required this.grupoOcupacional,
    required this.momento,
    required this.cumplio,
    required this.accionRealizada,
    required this.fecha,
  });
}
