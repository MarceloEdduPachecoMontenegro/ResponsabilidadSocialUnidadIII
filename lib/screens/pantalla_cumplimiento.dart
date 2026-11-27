import 'package:flutter/material.dart';
import '../data/auditoria_controller.dart';
import '../models/indicador_momento.dart';

class PantallaCumplimiento extends StatelessWidget {
  final AuditoriaController controller;

  const PantallaCumplimiento({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildEncabezadoResponsivo(context, isDark),
        const SizedBox(height: 16),
        Text(
          'Cumplimiento por Momento (OMS)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 10),
        ...controller.indicadores.map(
          (ind) => _buildTarjetaIndicador(context, ind, isDark),
        ),
        if (controller.historial.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Últimas observaciones registradas en sesión',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          ...controller.historial.take(5).map(
                (reg) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      reg.cumplio ? Icons.check_circle : Icons.cancel,
                      color: reg.cumplio ? Colors.green : Colors.red,
                    ),
                    title: Text(
                      reg.momento,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${reg.grupoOcupacional} • ${reg.accionRealizada}',
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }

  Widget _buildEncabezadoResponsivo(BuildContext context, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
        final global = controller.porcentajeGlobal;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E3A5F)
                          : const Color(0xFFE8EEF5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_hospital,
                      color: isDark
                          ? const Color(0xFF93C5FD)
                          : const Color(0xFF194D84),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.servicioUpss,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${controller.establecimiento} • RM 255-2016/MINSA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(
                      '$global%',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              if (isTablet) ...[
                const Divider(height: 24, thickness: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Total Observaciones: ${controller.totalObservaciones}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Flexible(
                      child: Text(
                        'ODS 3: Salud y Bienestar',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Flexible(
                      child: Text(
                        'Estado: Auditoría Activa',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTarjetaIndicador(
    BuildContext context,
    IndicadorMomento indicador,
    bool isDark,
  ) {
    final pct = indicador.porcentajeCumplimiento;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    indicador.nombreMomento,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$pct% (${indicador.cumplidos}/${indicador.totalObservaciones})',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: pct >= 80 ? Colors.green : Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              indicador.descripcion,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            _buildBarraProgresoProporcional(pct, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildBarraProgresoProporcional(int porcentaje, bool isDark) {
    final int flexLleno = porcentaje.clamp(0, 100);
    final int flexVacio = 100 - flexLleno;
    final Color colorLleno =
        flexLleno >= 80 ? const Color(0xFF2E7D32) : const Color(0xFFEF6C00);
    final Color colorFondo =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Container(
      height: 12,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            if (flexLleno > 0)
              Expanded(
                flex: flexLleno,
                child: Container(color: colorLleno),
              ),
            if (flexVacio > 0)
              Expanded(
                flex: flexVacio,
                child: Container(color: colorFondo),
              ),
          ],
        ),
      ),
    );
  }
}