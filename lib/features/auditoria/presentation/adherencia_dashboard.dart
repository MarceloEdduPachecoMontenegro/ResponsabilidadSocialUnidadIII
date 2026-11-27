import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../data/observacion_dto.dart';

class AdherenciaDashboardCard extends StatelessWidget {
  const AdherenciaDashboardCard({
    super.key,
    required this.observaciones,
  });

  final List<ObservacionDto> observaciones;

  double _porcentajeMomento(int numeroMomento) {
    final filtradas = observaciones
        .where((obs) => obs.numeroMomento == numeroMomento)
        .toList();
    if (filtradas.isEmpty) return 0;
    final cumplidas = filtradas.where((obs) => obs.cumplio).length;
    return (cumplidas / filtradas.length) * 100;
  }

  double get _adherenciaGlobal {
    if (observaciones.isEmpty) return 0;
    final cumplidas = observaciones.where((obs) => obs.cumplio).length;
    return (cumplidas / observaciones.length) * 100;
  }

  String get _resumenAccesible {
    final globalStr = _adherenciaGlobal.toStringAsFixed(1);
    final partes = List.generate(5, (index) {
      final m = index + 1;
      final pct = _porcentajeMomento(m).toStringAsFixed(0);
      return 'Momento $m: $pct%';
    }).join(', ');
    return 'Adherencia global del $globalStr% en ${observaciones.length} observaciones. $partes.';
  }

  @override
  Widget build(BuildContext context) {
    final porcentajes = List.generate(5, (i) => _porcentajeMomento(i + 1));
    final globalStr = _adherenciaGlobal.toStringAsFixed(1);

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Adherencia OMS (5 Momentos)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Chip(label: Text('Global: $globalStr%')),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: 100,
                  minY: 0,
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) {
                          if (value % 50 != 0) return const SizedBox.shrink();
                          return Text(
                            '${value.toInt()}%',
                            style: const TextStyle(fontSize: 11),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx > 4) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'M${idx + 1}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(5, (index) {
                    final pct = porcentajes[index];
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: pct,
                          width: 22,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              label: _resumenAccesible,
              child: Text(
                _resumenAccesible,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}