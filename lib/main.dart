import 'package:flutter/material.dart';

void main() => runApp(const JarvisApp());

const Color _bg = Color(0xFF070B13);
const Color _panel = Color(0xFF101A29);
const Color _cyan = Color(0xFF35D8F2);
const Color _muted = Color(0xFF8EA5BA);

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'J.A.R.V.I.S.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.dark(
          primary: _cyan,
          secondary: Color(0xFF1687B8),
          surface: _panel,
        ),
        fontFamily: 'Arial',
        useMaterial3: true,
      ),
      home: const JarvisShell(),
    );
  }
}

class JarvisShell extends StatefulWidget {
  const JarvisShell({super.key});

  @override
  State<JarvisShell> createState() => _JarvisShellState();
}

class _JarvisShellState extends State<JarvisShell> {
  int _selected = 0;

  static const _sections = [
    ('Inicio', Icons.grid_view_rounded),
    ('Conversación', Icons.forum_rounded),
    ('Dispositivos', Icons.devices_rounded),
    ('Herramientas', Icons.widgets_rounded),
    ('Historial', Icons.history_rounded),
    ('Ajustes', Icons.settings_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      drawer: wide ? null : Drawer(
        backgroundColor: _panel,
        child: SafeArea(child: _navigation()),
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide) SizedBox(width: 248, child: _navigation()),
            Expanded(
              child: Column(
                children: [
                  _topBar(wide),
                  Expanded(child: _content()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B121E),
        border: Border(right: BorderSide(color: Color(0xFF1A3042))),
      ),
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                border: Border.all(color: _cyan.withValues(alpha: .7)),
                borderRadius: BorderRadius.circular(13),
                color: _cyan.withValues(alpha: .08),
              ),
              child: const Icon(Icons.blur_circular, color: _cyan, size: 27),
            ),
            const SizedBox(width: 11),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('J.A.R.V.I.S.', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
              Text('PERSONAL SYSTEM', style: TextStyle(fontSize: 9, color: _muted, letterSpacing: 1.7)),
            ]),
          ]),
          const SizedBox(height: 38),
          const Text('SISTEMA', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(_sections.length, (i) {
            final selected = _selected == i;
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selected = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
                  decoration: BoxDecoration(
                    color: selected ? _cyan.withValues(alpha: .12) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: selected ? Border.all(color: _cyan.withValues(alpha: .25)) : null,
                  ),
                  child: Row(children: [
                    Icon(_sections[i].$2, size: 19, color: selected ? _cyan : _muted),
                    const SizedBox(width: 13),
                    Text(_sections[i].$1, style: TextStyle(color: selected ? Colors.white : _muted, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                    const Spacer(),
                    if (selected) Container(width: 5, height: 5, decoration: const BoxDecoration(color: _cyan, shape: BoxShape.circle)),
                  ]),
                ),
              ),
            );
          }),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFF1B3448))),
            child: const Row(children: [
              Icon(Icons.shield_outlined, color: _cyan, size: 18),
              SizedBox(width: 9),
              Expanded(child: Text('Privacidad y permisos primero', style: TextStyle(color: _muted, fontSize: 11))),
            ]),
          ),
          const SizedBox(height: 10),
          const Text('BUILD 0.1.0  •  FOUNDATION', style: TextStyle(color: Color(0xFF52677B), fontSize: 9, letterSpacing: 1.1)),
        ],
      ),
    );
  }

  Widget _topBar(bool wide) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF17283A)))),
      child: Row(children: [
        if (!wide) Builder(builder: (context) => IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu, color: _muted),
        )),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('CENTRO DE CONTROL', style: TextStyle(fontSize: 10, color: _muted, letterSpacing: 2)),
          SizedBox(height: 3),
          Text('Sistema principal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ]),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(color: const Color(0xFF10251F), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF1D604A))),
          child: const Row(children: [
            Icon(Icons.circle, size: 7, color: Color(0xFF4DDA9B)),
            SizedBox(width: 7),
            Text('INTERFAZ INICIADA', style: TextStyle(fontSize: 9, color: Color(0xFF83DDB7), letterSpacing: 1)),
          ]),
        ),
        const SizedBox(width: 12),
        const CircleAvatar(radius: 17, backgroundColor: Color(0xFF183149), child: Icon(Icons.person_outline, size: 19, color: _cyan)),
      ]),
    );
  }

  Widget _content() {
    if (_selected != 0) {
      return _placeholder(_sections[_selected].$1);
    }
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 650;
      return SingleChildScrollView(
        padding: EdgeInsets.all(compact ? 18 : 30),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('BUENOS DÍAS, JEFE', style: TextStyle(color: _cyan, fontSize: 10, letterSpacing: 2.4, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('¿En qué puedo ayudarte?', style: TextStyle(fontSize: compact ? 25 : 32, fontWeight: FontWeight.w300, letterSpacing: -.5)),
          const SizedBox(height: 7),
          const Text('Tu centro de operaciones personal.', style: TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 25),
          _heroPanel(compact),
          const SizedBox(height: 22),
          Row(children: [
            const Text('MÓDULOS DEL SISTEMA', style: TextStyle(fontSize: 10, color: _muted, letterSpacing: 2, fontWeight: FontWeight.bold)),
            const Spacer(),
            const Text('PREPARADOS PARA INTEGRACIÓN', style: TextStyle(fontSize: 8, color: Color(0xFF668095), letterSpacing: 1)),
          ]),
          const SizedBox(height: 13),
          GridView.count(
            crossAxisCount: compact ? 2 : 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: compact ? 1.35 : 1.8,
            children: const [
              ModuleCard(icon: Icons.forum_outlined, title: 'Conversación', subtitle: 'Motor de diálogo', status: 'PENDIENTE'),
              ModuleCard(icon: Icons.mic_none_rounded, title: 'Voz', subtitle: 'Escucha y respuesta', status: 'PENDIENTE'),
              ModuleCard(icon: Icons.memory_rounded, title: 'Memoria', subtitle: 'Contexto personal', status: 'PENDIENTE'),
              ModuleCard(icon: Icons.devices_other_rounded, title: 'Dispositivos', subtitle: 'Windows + Android', status: 'PENDIENTE'),
              ModuleCard(icon: Icons.calendar_month_outlined, title: 'Organización', subtitle: 'Calendario y tareas', status: 'PENDIENTE'),
              ModuleCard(icon: Icons.extension_outlined, title: 'Integraciones', subtitle: 'Servicios externos', status: 'PENDIENTE'),
            ],
          ),
          const SizedBox(height: 22),
          const Text('ESTADO DEL PROYECTO', style: TextStyle(fontSize: 10, color: _muted, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _statusPanel(),
          const SizedBox(height: 28),
          const Center(child: Text('J.A.R.V.I.S.  •  JUST A RATHER VERY INTELLIGENT SYSTEM', style: TextStyle(color: Color(0xFF52677B), fontSize: 9, letterSpacing: 1.1))),
        ]),
      );
    });
  }

  Widget _heroPanel(bool compact) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 19 : 25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(colors: [Color(0xFF102B40), Color(0xFF101A2B), Color(0xFF111827)]),
        border: Border.all(color: _cyan.withValues(alpha: .25)),
        boxShadow: [BoxShadow(color: _cyan.withValues(alpha: .05), blurRadius: 28, spreadRadius: 2)],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('NÚCLEO J.A.R.V.I.S.', style: TextStyle(color: _cyan, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text('Todo comienza\naquí.', style: TextStyle(fontSize: compact ? 25 : 34, height: 1.12, fontWeight: FontWeight.w300)),
          const SizedBox(height: 10),
          const Text('La estructura está preparada. Las capacidades se irán conectando por módulos.', style: TextStyle(color: _muted, fontSize: 12, height: 1.5)),
          const SizedBox(height: 17),
          OutlinedButton.icon(
            onPressed: () => setState(() => _selected = 1),
            icon: const Icon(Icons.arrow_forward, size: 15),
            label: const Text('Abrir conversación'),
            style: OutlinedButton.styleFrom(foregroundColor: _cyan, side: BorderSide(color: _cyan.withValues(alpha: .55))),
          ),
        ])),
        if (!compact) const SizedBox(width: 20),
        if (!compact) const _CoreGraphic(),
      ]),
    );
  }

  Widget _statusPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF1B3043))),
      child: const Column(children: [
        _StatusRow(label: 'Interfaz de usuario', value: 'Preparada', ready: true),
        Divider(color: Color(0xFF203247), height: 20),
        _StatusRow(label: 'Motor de inteligencia artificial', value: 'Sin conectar', ready: false),
        Divider(color: Color(0xFF203247), height: 20),
        _StatusRow(label: 'Memoria persistente', value: 'Pendiente', ready: false),
        Divider(color: Color(0xFF203247), height: 20),
        _StatusRow(label: 'Conexión entre dispositivos', value: 'Pendiente', ready: false),
      ]),
    );
  }

  Widget _placeholder(String title) {
    return Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 430),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF203247))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.construction_outlined, color: _cyan, size: 38),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Este módulo forma parte de la estructura inicial. Su funcionalidad real se implementará en una siguiente fase.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
          const SizedBox(height: 18),
          const Text('MÓDULO PENDIENTE', style: TextStyle(color: _cyan, fontSize: 9, letterSpacing: 2)),
        ]),
      ),
    ));
  }
}

class ModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String status;
  const ModuleCard({super.key, required this.icon, required this.title, required this.subtitle, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF1B3043))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          Icon(icon, color: _cyan, size: 20),
          const Spacer(),
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFD49A4A), shape: BoxShape.circle)),
        ]),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: _muted)),
          const SizedBox(height: 7),
          Text(status, style: const TextStyle(fontSize: 8, color: Color(0xFFD5A65E), letterSpacing: 1.1)),
        ]),
      ]),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final String value;
  final bool ready;
  const _StatusRow({required this.label, required this.value, required this.ready});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(ready ? Icons.check_circle_outline : Icons.radio_button_unchecked, color: ready ? const Color(0xFF4DDA9B) : _muted, size: 17),
    const SizedBox(width: 10),
    Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
    Text(value, style: TextStyle(color: ready ? const Color(0xFF83DDB7) : _muted, fontSize: 11)),
  ]);
}

class _CoreGraphic extends StatelessWidget {
  const _CoreGraphic();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170, height: 170,
      child: Stack(alignment: Alignment.center, children: [
        Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _cyan.withValues(alpha: .12), width: 1))),
        Container(width: 126, height: 126, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _cyan.withValues(alpha: .28), width: 1.2))),
        Container(width: 91, height: 91, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [_cyan.withValues(alpha: .22), const Color(0xFF123047)]), border: Border.all(color: _cyan.withValues(alpha: .65), width: 1.5), boxShadow: [BoxShadow(color: _cyan.withValues(alpha: .16), blurRadius: 25)])),
        const Icon(Icons.blur_circular, color: _cyan, size: 48),
        Positioned(top: 5, right: 31, child: _dot()),
        Positioned(bottom: 22, left: 12, child: _dot()),
        Positioned(bottom: 18, right: 13, child: _dot()),
      ]),
    );
  }

  Widget _dot() => Container(width: 5, height: 5, decoration: const BoxDecoration(color: _cyan, shape: BoxShape.circle, boxShadow: [BoxShadow(color: _cyan, blurRadius: 8)]));
}
