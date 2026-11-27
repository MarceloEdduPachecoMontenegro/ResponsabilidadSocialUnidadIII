import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../models/indicador_momento.dart';
import '../bloc/observaciones_bloc.dart';
import '../data/observacion_dto.dart';
import '../data/observaciones_repository.dart';
import 'adherencia_dashboard.dart';

class ObservacionesAuditView extends StatelessWidget {
  const ObservacionesAuditView({
    super.key,
    required this.establecimiento,
    required this.servicioUpss,
  });

  final String establecimiento;
  final String servicioUpss;

  static const List<String> _momentosOms = [
    '1. Antes de tocar al paciente',
    '2. Antes de realizar tarea limpia/aséptica',
    '3. Después del riesgo de exposición a líquidos',
    '4. Después de tocar al paciente',
    '5. Después del contacto con el entorno del paciente',
  ];

  static const List<String> _gruposOcupacionales = [
    'Médico',
    'Enfermero/a',
    'Técnico/a de enfermería',
    'Obstetra',
    'Otro personal de salud',
  ];

  Future<void> _abrirFormulario(
    BuildContext context, {
    ObservacionDto? existente,
  }) async {
    int numeroMomento = existente?.numeroMomento ?? 1;
    String grupo = existente?.grupoOcupacional ?? _gruposOcupacionales.first;
    bool cumplio = existente?.cumplio ?? true;
    final accionCtrl = TextEditingController(
      text: existente?.accionRealizada ?? '',
    );
    final formKey = GlobalKey<FormState>();

    final guardado = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: Text(
                existente == null
                    ? 'Nueva observación (RM 255-2016)'
                    : 'Editar observación',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: numeroMomento,
                        decoration: const InputDecoration(
                          labelText: 'Momento OMS (1 al 5)',
                        ),
                        items: List.generate(_momentosOms.length, (i) {
                          final num = i + 1;
                          return DropdownMenuItem<int>(
                            value: num,
                            child: Text(
                              _momentosOms[i],
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) {
                            setStateDialog(() => numeroMomento = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _gruposOcupacionales.contains(grupo)
                            ? grupo
                            : _gruposOcupacionales.first,
                        decoration: const InputDecoration(
                          labelText: 'Grupo ocupacional',
                        ),
                        items: _gruposOcupacionales
                            .map(
                              (g) => DropdownMenuItem<String>(
                                value: g,
                                child: Text(g),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setStateDialog(() => grupo = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: accionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Acción realizada',
                          hintText: 'Ej. Fricción con alcohol gel 30s',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa la acción realizada';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Cumplió higiene de manos'),
                        value: cumplio,
                        onChanged: (val) => setStateDialog(() => cumplio = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.pop(ctx, true);
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (guardado != true || !context.mounted) {
      accionCtrl.dispose();
      return;
    }

    final entidad = RegistroAuditoria(
      establecimiento: existente?.establecimiento ?? establecimiento,
      servicioUpss: existente?.servicioUpss ?? servicioUpss,
      grupoOcupacional: grupo,
      momento: _momentosOms[numeroMomento - 1],
      cumplio: cumplio,
      accionRealizada: accionCtrl.text.trim(),
      fecha: existente?.fechaHora ?? DateTime.now(),
    );

    final bloc = context.read<ObservacionesBloc>();
    if (existente == null) {
      bloc.add(
        ObservacionCreada(
          observacion: entidad,
          numeroMomento: numeroMomento,
        ),
      );
    } else {
      bloc.add(
        ObservacionActualizada(
          id: existente.id,
          observacion: entidad,
          numeroMomento: numeroMomento,
        ),
      );
    }

    accionCtrl.dispose();
  }

  Future<bool> _confirmarEliminacion(
    BuildContext context,
    ObservacionDto item,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar observación'),
        content: Text(
          '¿Seguro que deseas eliminar el registro de "${item.grupoOcupacional}" en ${item.momento}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      context.read<ObservacionesBloc>().add(ObservacionEliminada(item.id));
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auditoría de Higiene de Manos'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: BlocBuilder<ObservacionesBloc, ObservacionesState>(
        builder: (context, state) {
          return switch (state.status) {
            ObservacionesStatus.inicial ||
            ObservacionesStatus.cargando =>
              const Center(child: CircularProgressIndicator()),
            ObservacionesStatus.error => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        state.mensajeError ??
                            'Ocurrió un error al cargar las observaciones.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context
                            .read<ObservacionesBloc>()
                            .add(const ObservacionesSuscrita()),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            ObservacionesStatus.vacio => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.fact_check_outlined, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        'Aún no hay observaciones registradas.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => _abrirFormulario(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Nueva observación'),
                      ),
                    ],
                  ),
                ),
              ),
            ObservacionesStatus.listo => ListView.builder(
                padding: const EdgeInsets.only(bottom: 84),
                itemCount: state.items.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return AdherenciaDashboardCard(observaciones: state.items);
                  }
                  final item = state.items[index - 1];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Dismissible(
                      key: ValueKey(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: Theme.of(context).colorScheme.error,
                        child: Icon(
                          Icons.delete,
                          color: Theme.of(context).colorScheme.onError,
                        ),
                      ),
                      confirmDismiss: (_) =>
                          _confirmarEliminacion(context, item),
                      child: Card(
                        child: ListTile(
                          leading: Icon(
                            item.cumplio
                                ? Icons.check_circle
                                : Icons.cancel_outlined,
                            color: item.cumplio ? Colors.green : Colors.red,
                          ),
                          title: Text(item.momento),
                          subtitle: Text(
                            '${item.grupoOcupacional} · ${item.accionRealizada}\n${item.establecimiento} — ${item.servicioUpss}',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Editar',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _abrirFormulario(context, existente: item),
                              ),
                              IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    _confirmarEliminacion(context, item),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          };
        },
      ),
    );
  }
}

class ObservacionesPage extends StatelessWidget {
  const ObservacionesPage({
    super.key,
    required this.repository,
    this.establecimiento = 'Hospital Regional del Cusco',
    this.servicioUpss = 'Medicina General',
  });

  final ObservacionesRepository repository;
  final String establecimiento;
  final String servicioUpss;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ObservacionesBloc>(
      create: (_) =>
          ObservacionesBloc(repository)..add(const ObservacionesSuscrita()),
      child: ObservacionesAuditView(
        establecimiento: establecimiento,
        servicioUpss: servicioUpss,
      ),
    );
  }
}