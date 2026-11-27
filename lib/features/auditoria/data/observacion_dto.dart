import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/indicador_momento.dart';

class ObservacionDto {
  final String id;
  final int numeroMomento;
  final String momento;
  final String grupoOcupacional;
  final String accionRealizada;
  final bool cumplio;
  final String establecimiento;
  final String servicioUpss;
  final DateTime fechaHora;
  final DateTime? creadoEn;

  const ObservacionDto({
    required this.id,
    required this.numeroMomento,
    required this.momento,
    required this.grupoOcupacional,
    required this.accionRealizada,
    required this.cumplio,
    required this.establecimiento,
    required this.servicioUpss,
    required this.fechaHora,
    this.creadoEn,
  });

  factory ObservacionDto.desdeEntidad(
    RegistroAuditoria entidad, {
    String id = '',
    required int numeroMomento,
  }) {
    return ObservacionDto(
      id: id,
      numeroMomento: numeroMomento,
      momento: entidad.momento,
      grupoOcupacional: entidad.grupoOcupacional,
      accionRealizada: entidad.accionRealizada,
      cumplio: entidad.cumplio,
      establecimiento: entidad.establecimiento,
      servicioUpss: entidad.servicioUpss,
      fechaHora: entidad.fecha,
      creadoEn: entidad.fecha,
    );
  }

  factory ObservacionDto.desdeDocumento(DocumentSnapshot doc) {
    final raw = doc.data();
    final Map<String, dynamic> data =
        raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final tsFecha = data['fechaHora'] as Timestamp?;
    final tsCreado = data['creadoEn'] as Timestamp?;

    return ObservacionDto(
      id: doc.id,
      numeroMomento: (data['numeroMomento'] as num?)?.toInt() ?? 1,
      momento: data['momento'] as String? ?? '',
      grupoOcupacional: data['grupoOcupacional'] as String? ?? '',
      accionRealizada: data['accionRealizada'] as String? ?? '',
      cumplio: data['cumplio'] as bool? ?? false,
      establecimiento: data['establecimiento'] as String? ?? '',
      servicioUpss: data['servicioUpss'] as String? ?? '',
      fechaHora: tsFecha?.toDate() ?? DateTime.now(),
      creadoEn: tsCreado?.toDate(),
    );
  }

  Map<String, dynamic> aMapaParaCrear() {
    return {
      'numeroMomento': numeroMomento,
      'momento': momento,
      'grupoOcupacional': grupoOcupacional,
      'accionRealizada': accionRealizada,
      'cumplio': cumplio,
      'establecimiento': establecimiento,
      'servicioUpss': servicioUpss,
      'fechaHora': Timestamp.fromDate(fechaHora),
      'creadoEn': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> aMapaParaActualizar() {
    return {
      'numeroMomento': numeroMomento,
      'momento': momento,
      'grupoOcupacional': grupoOcupacional,
      'accionRealizada': accionRealizada,
      'cumplio': cumplio,
      'establecimiento': establecimiento,
      'servicioUpss': servicioUpss,
      'fechaHora': Timestamp.fromDate(fechaHora),
    };
  }

  RegistroAuditoria aEntidad() {
    return RegistroAuditoria(
      establecimiento: establecimiento,
      servicioUpss: servicioUpss,
      grupoOcupacional: grupoOcupacional,
      momento: momento,
      cumplio: cumplio,
      accionRealizada: accionRealizada,
      fecha: fechaHora,
    );
  }
}
