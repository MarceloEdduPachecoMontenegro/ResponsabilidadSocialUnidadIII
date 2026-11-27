import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/auditoria_controller.dart';
import 'features/auditoria/bloc/observaciones_bloc.dart';
import 'features/auditoria/data/observaciones_repository.dart';
import 'firebase_options.dart';
import 'models/indicador_momento.dart';
import 'screens/pantalla_cumplimiento.dart';

const String _uidAuditoria = 'auditor_demo_cusco';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ManosSegurasApp());
}

class ManosSegurasApp extends StatefulWidget {
  const ManosSegurasApp({super.key});

  @override
  State<ManosSegurasApp> createState() => _ManosSegurasAppState();
}

class _ManosSegurasAppState extends State<ManosSegurasApp> {
  final AuditoriaController _controller = AuditoriaController();
  late final ObservacionesFirestoreRepository _firestoreRepository;
  late final ObservacionesBloc _observacionesBloc;

  @override
  void initState() {
    super.initState();
    _firestoreRepository = ObservacionesFirestoreRepository(
      FirebaseFirestore.instance,
      _uidAuditoria,
    );
    _observacionesBloc = ObservacionesBloc(_firestoreRepository)
      ..add(const ObservacionesSuscrita());
  }

  @override
  void dispose() {
    _observacionesBloc.close();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ObservacionesBloc>.value(
      value: _observacionesBloc,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'ManosSeguras - Auditoría ODS 3',
            debugShowCheckedModeBanner: false,
            themeMode: _controller.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF194D84),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF194D84),
                brightness: Brightness.dark,
              ),
            ),
            home: PantallaPrincipal(controller: _controller),
          );
        },
      ),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  final AuditoriaController controller;

  const PantallaPrincipal({super.key, required this.controller});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indiceActual = 0;

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      PantallaCumplimiento(controller: widget.controller),
      PantallaRegistroAuditoria(
        controller: widget.controller,
        onGuardado: () => setState(() => _indiceActual = 0),
      ),
      PantallaServicio(
        controller: widget.controller,
        onActualizado: () => setState(() => _indiceActual = 0),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ManosSeguras • ODS 3'),
        actions: [
          IconButton(
            tooltip: 'Cambiar tema claro/oscuro',
            onPressed: widget.controller.alternarTema,
            icon: Icon(
              widget.controller.themeMode == ThemeMode.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
          ),
        ],
      ),
      body: pantallas[_indiceActual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (idx) => setState(() => _indiceActual = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Cumplimiento',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_task_outlined),
            selectedIcon: Icon(Icons.add_task),
            label: 'Auditar 5M',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_hospital_outlined),
            selectedIcon: Icon(Icons.local_hospital),
            label: 'Servicio UPSS',
          ),
        ],
      ),
    );
  }
}

class PantallaRegistroAuditoria extends StatefulWidget {
  final AuditoriaController controller;
  final VoidCallback onGuardado;

  const PantallaRegistroAuditoria({
    super.key,
    required this.controller,
    required this.onGuardado,
  });

  @override
  State<PantallaRegistroAuditoria> createState() =>
      _PantallaRegistroAuditoriaState();
}

class _PantallaRegistroAuditoriaState extends State<PantallaRegistroAuditoria> {
  int _momentoSeleccionado = 0;
  String _grupoOcupacional = 'Enfermería';
  String _accionRealizada = 'Fricción con alcohol gel';
  bool _cumplio = true;

  @override
  Widget build(BuildContext context) {
    final momentos = widget.controller.indicadores;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Nueva Observación (RM 255-2016/MINSA)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _momentoSeleccionado,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Momento de Higiene de Manos (OMS)',
            border: OutlineInputBorder(),
          ),
          items: List.generate(
            momentos.length,
            (i) => DropdownMenuItem(
              value: i,
              child: Text(
                momentos[i].nombreMomento,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          onChanged: (val) {
            if (val != null) setState(() => _momentoSeleccionado = val);
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _grupoOcupacional,
          decoration: const InputDecoration(
            labelText: 'Personal de Salud Evaluado',
            border: OutlineInputBorder(),
          ),
          items: const [
            'Médico',
            'Enfermería',
            'Técnico de Enfermería',
            'Interno',
          ].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _grupoOcupacional = val);
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _accionRealizada,
          decoration: const InputDecoration(
            labelText: 'Acción Observada',
            border: OutlineInputBorder(),
          ),
          items: const [
            'Fricción con alcohol gel',
            'Lavado con agua y jabón',
            'Omitió higiene de manos',
          ].map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _accionRealizada = val;
                _cumplio = val != 'Omitió higiene de manos';
              });
            }
          },
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('Cumplió correctamente el protocolo'),
          subtitle: Text(_cumplio ? 'Evaluación positiva' : 'Incumplimiento'),
          value: _cumplio,
          onChanged: (val) => setState(() => _cumplio = val),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () {
            final momentoNombre = momentos[_momentoSeleccionado].nombreMomento;
            final registro = RegistroAuditoria(
              establecimiento: widget.controller.establecimiento,
              servicioUpss: widget.controller.servicioUpss,
              grupoOcupacional: _grupoOcupacional,
              momento: momentoNombre,
              cumplio: _cumplio,
              accionRealizada: _accionRealizada,
              fecha: DateTime.now(),
            );

            context.read<ObservacionesBloc>().add(
                  ObservacionCreada(
                    observacion: registro,
                    numeroMomento: _momentoSeleccionado + 1,
                  ),
                );

            widget.controller.agregarObservacion(
              indiceMomento: _momentoSeleccionado,
              grupoOcupacional: _grupoOcupacional,
              accionRealizada: _accionRealizada,
              cumplio: _cumplio,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Observación enviada a Firestore y panel actualizado',
                ),
              ),
            );
            widget.onGuardado();
          },
          icon: const Icon(Icons.save),
          label: const Text('Guardar Observación'),
        ),
      ],
    );
  }
}

class PantallaServicio extends StatefulWidget {
  final AuditoriaController controller;
  final VoidCallback onActualizado;

  const PantallaServicio({
    super.key,
    required this.controller,
    required this.onActualizado,
  });

  @override
  State<PantallaServicio> createState() => _PantallaServicioState();
}

class _PantallaServicioState extends State<PantallaServicio> {
  late final TextEditingController _estabCtrl;
  String _upss = 'Medicina General';

  @override
  void initState() {
    super.initState();
    _estabCtrl = TextEditingController(text: widget.controller.establecimiento);
    _upss = widget.controller.servicioUpss;
  }

  @override
  void dispose() {
    _estabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Configuración del Establecimiento y UPSS',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _estabCtrl,
          decoration: const InputDecoration(
            labelText: 'Establecimiento de Salud',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.apartment),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _upss,
          decoration: const InputDecoration(
            labelText: 'Unidad Productora de Servicios (UPSS)',
            border: OutlineInputBorder(),
          ),
          items: const [
            'Medicina General',
            'Emergencia',
            'Unidad de Cuidados Intensivos (UCI)',
            'Pediatría',
            'Cirugía',
          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _upss = val);
          },
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () {
            widget.controller.actualizarServicio(
              establecimiento: _estabCtrl.text.trim().isEmpty
                  ? 'Hospital Regional del Cusco'
                  : _estabCtrl.text.trim(),
              servicioUpss: _upss,
            );
            widget.onActualizado();
          },
          icon: const Icon(Icons.check),
          label: const Text('Aplicar al Panel'),
        ),
      ],
    );
  }
}