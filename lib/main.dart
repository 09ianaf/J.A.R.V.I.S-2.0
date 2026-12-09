import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JarvisApp());
}

const bg = Color(0xFF070B13);
const panel = Color(0xFF101A29);
const cyan = Color(0xFF35D8F2);
const muted = Color(0xFF8EA5BA);
const green = Color(0xFF4DDA9B);

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'J.A.R.V.I.S.', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: cyan, secondary: Color(0xFF1687B8), surface: panel),
      useMaterial3: true, fontFamily: 'Arial',
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFF09121E),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF294055))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF294055))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: cyan)),
      ),
    ),
    home: const JarvisShell(),
  );
}

class JarvisShell extends StatefulWidget {
  const JarvisShell({super.key});
  @override
  State<JarvisShell> createState() => _JarvisShellState();
}

class _JarvisShellState extends State<JarvisShell> {
  int selected = 0;
  bool loading = true, compact = false, animations = true;
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDay = DateTime.now();
  List<Map<String,dynamic>> notes = [], tasks = [], events = [], history = [];
  final sections = const [
    ('Inicio', Icons.grid_view_rounded), ('Notas', Icons.sticky_note_2_outlined),
    ('Tareas', Icons.check_circle_outline), ('Calendario', Icons.calendar_month_outlined),
    ('Windows', Icons.desktop_windows_rounded), ('Historial', Icons.history_rounded), ('Ajustes', Icons.settings_rounded),
  ];

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    List<Map<String,dynamic>> read(String key) {
      try { return (jsonDecode(p.getString(key) ?? '[]') as List).map((e) => Map<String,dynamic>.from(e)).toList(); }
      catch (_) { return []; }
    }
    if (!mounted) return;
    setState(() {
      notes=read('jarvis_notes'); tasks=read('jarvis_tasks');
      events=read('jarvis_events'); history=read('jarvis_history');
      compact=p.getBool('jarvis_compact') ?? false;
      animations=p.getBool('jarvis_animations') ?? true; loading=false;
    });
  }

  Future<void> save(String key, List<Map<String,dynamic>> list) async {
    final p=await SharedPreferences.getInstance();
    await p.setString(key,jsonEncode(list));
  }
  Future<void> log(String action,String detail) async {
    setState(() {
      history.insert(0, {'action':action,'detail':detail,'at':DateTime.now().toIso8601String()});
      if(history.length>150) history=history.take(150).toList();
    });
    await save('jarvis_history',history);
  }
  String dateLabel(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
  String monthName(int m) => const ['Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'][m-1];
  bool sameDay(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;

  @override
  Widget build(BuildContext context) {
    final wide=MediaQuery.sizeOf(context).width>=850;
    return Scaffold(
      drawer: wide?null:Drawer(backgroundColor:panel,child:SafeArea(child:navigation())),
      body: SafeArea(child:Row(children:[
        if(wide) SizedBox(width:248,child:navigation()),
        Expanded(child:Column(children:[
          topBar(wide),
          Expanded(child:loading?const Center(child:CircularProgressIndicator(color:cyan)):content()),
        ])),
      ])),
    );
  }

  Widget navigation()=>Container(
    padding:const EdgeInsets.fromLTRB(16,22,16,16),
    decoration:const BoxDecoration(color:Color(0xFF0B121E),border:Border(right:BorderSide(color:Color(0xFF1A3042)))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[
        Icon(Icons.blur_circular,color:cyan,size:38),SizedBox(width:10),
        Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('J.A.R.V.I.S.',style:TextStyle(fontSize:17,fontWeight:FontWeight.w800,letterSpacing:1.4)),
          Text('PERSONAL SYSTEM',style:TextStyle(fontSize:9,color:muted,letterSpacing:1.7)),
        ]),
      ]),
      const SizedBox(height:38),
      const Text('SISTEMA',style:TextStyle(color:muted,fontSize:10,letterSpacing:2)),
      const SizedBox(height:12),
      ...List.generate(sections.length,(i)=>Padding(
        padding:const EdgeInsets.only(bottom:5),
        child:ListTile(
          dense:true,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(11)),
          selected:selected==i,selectedTileColor:cyan.withValues(alpha:.12),
          leading:Icon(sections[i].$2,color:selected==i?cyan:muted,size:19),
          title:Text(sections[i].$1,style:TextStyle(color:selected==i?Colors.white:muted,fontSize:13)),
          onTap:(){setState(()=>selected=i);if(MediaQuery.sizeOf(context).width<850)Navigator.of(context).maybePop();},
        ),
      )),
      const Spacer(),
      const ListTile(dense:true,leading:Icon(Icons.shield_outlined,color:cyan),title:Text('Datos guardados localmente',style:TextStyle(color:muted,fontSize:10))),
      const Text('BUILD 0.2.0 • CORE',style:TextStyle(color:Color(0xFF52677B),fontSize:9,letterSpacing:1)),
    ]),
  );

  Widget topBar(bool wide)=>Container(
    height:70,padding:const EdgeInsets.symmetric(horizontal:20),
    decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0xFF17283A)))),
    child:Row(children:[
      if(!wide) Builder(builder:(c)=>IconButton(onPressed:()=>Scaffold.of(c).openDrawer(),icon:const Icon(Icons.menu,color:muted))),
      Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('CENTRO DE CONTROL',style:TextStyle(color:muted,fontSize:9,letterSpacing:2)),
        Text(sections[selected].$1,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w600)),
      ]),
      const Spacer(),
      Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),decoration:BoxDecoration(color:const Color(0xFF10251F),borderRadius:BorderRadius.circular(20),border:Border.all(color:const Color(0xFF1D604A))),
        child:const Row(children:[Icon(Icons.circle,size:7,color:green),SizedBox(width:7),Text('NÚCLEO ACTIVO',style:TextStyle(color:Color(0xFF83DDB7),fontSize:9,letterSpacing:1))])),
    ]),
  );

  Widget content()=>switch(selected){1=>notesPage(),2=>tasksPage(),3=>calendarPage(),4=>windowsPage(),5=>historyPage(),6=>settingsPage(),_=>homePage()};
  Widget page(Widget child)=>SingleChildScrollView(padding:EdgeInsets.all(compact?15:27),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1150),child:child));
  Widget heading(String title,String sub)=>Padding(padding:const EdgeInsets.only(bottom:18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w500)),const SizedBox(height:5),Text(sub,style:const TextStyle(color:muted,fontSize:12)),
  ]));
  Widget addButton(String label,VoidCallback fn)=>Align(alignment:Alignment.centerRight,child:FilledButton.icon(onPressed:fn,icon:const Icon(Icons.add,size:16),label:Text(label),style:FilledButton.styleFrom(backgroundColor:cyan,foregroundColor:bg)));
  Widget empty(IconData icon,String title,String sub)=>Container(width:double.infinity,padding:const EdgeInsets.all(28),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF29445A))),child:Column(children:[
    Icon(icon,color:cyan,size:30),const SizedBox(height:12),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:5),Text(sub,textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:11)),
  ]));

  Widget homePage(){
    final open=tasks.where((e)=>e['done']!=true).length;
    final today=events.where((e){final d=DateTime.tryParse('${e['date']}');return d!=null&&sameDay(d,DateTime.now());}).length;
    return page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('BUENOS DÍAS, JEFE',style:TextStyle(color:cyan,fontSize:10,letterSpacing:2.4)),
      const SizedBox(height:8),const Text('¿En qué puedo ayudarte?',style:TextStyle(fontSize:30,fontWeight:FontWeight.w300)),
      const SizedBox(height:7),const Text('Tu centro de operaciones personal.',style:TextStyle(color:muted,fontSize:13)),
      const SizedBox(height:23),
      Container(width:double.infinity,padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),gradient:const LinearGradient(colors:[Color(0xFF102B40),Color(0xFF101A2B)]),border:Border.all(color:cyan.withValues(alpha:.25))),child:const Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('NÚCLEO J.A.R.V.I.S.',style:TextStyle(color:cyan,fontSize:9,letterSpacing:2)),
          SizedBox(height:10),Text('Tu organización,\\nbajo control.',style:TextStyle(fontSize:29,fontWeight:FontWeight.w300)),
          SizedBox(height:8),Text('Notas, tareas y calendario ya funcionan en este dispositivo.',style:TextStyle(color:muted,fontSize:12)),
        ])),
        Icon(Icons.blur_circular,color:cyan,size:76),
      ])),
      const SizedBox(height:22),const Text('RESUMEN DEL SISTEMA',style:TextStyle(color:muted,fontSize:10,letterSpacing:2)),
      const SizedBox(height:12),
      LayoutBuilder(builder:(c,box)=>GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:box.maxWidth<560?2:4,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:1.5,children:[
        summary('Notas','${notes.length}',Icons.sticky_note_2),summary('Pendientes','$open',Icons.task_alt),summary('Eventos hoy','$today',Icons.event),summary('Actividad','${history.length}',Icons.history),
      ])),
      const SizedBox(height:20),const Text('ACCESO RÁPIDO',style:TextStyle(color:muted,fontSize:10,letterSpacing:2)),const SizedBox(height:10),
      Wrap(spacing:8,runSpacing:8,children:[
        OutlinedButton.icon(onPressed:()=>editNote(),icon:const Icon(Icons.add),label:const Text('Nueva nota')),
        OutlinedButton.icon(onPressed:()=>editTask(),icon:const Icon(Icons.add_task),label:const Text('Nueva tarea')),
        OutlinedButton.icon(onPressed:()=>editEvent(),icon:const Icon(Icons.event),label:const Text('Nuevo evento')),
      ]),
      const SizedBox(height:18),const Text('El módulo de Windows permite abrir herramientas del sistema desde esta aplicación de escritorio. La IA sigue reservada para el final.',style:TextStyle(color:muted,fontSize:11,height:1.5)),
    ]));
  }
  Widget summary(String title,String value,IconData icon)=>Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(13),border:Border.all(color:const Color(0xFF1B3043))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    Icon(icon,color:cyan),Text(value,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w600)),Text(title,style:const TextStyle(color:muted,fontSize:10)),
  ]));

  bool get isWindowsHost => !kIsWeb && Platform.isWindows;

  Future<void> runWindowsAction(String label,String executable) async {
    if (!isWindowsHost) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Esta acción solo está disponible en la aplicación de Windows.')));
      return;
    }
    final approved=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      backgroundColor:panel,
      title:const Text('Confirmar acción'),
      content:Text('J.A.R.V.I.S. va a abrir $label en este PC. ¿Quieres continuar?'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Abrir')),
      ],
    ))??false;
    if(!approved)return;
    try {
      await Process.start(executable, const [], mode:ProcessStartMode.detached);
      await log('Aplicación abierta',label);
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$label se ha iniciado.')));
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('No se pudo abrir $label. Comprueba que esté disponible en Windows.')));
    }
  }

  Widget windowsPage()=>page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    heading('Control de Windows','Abre aplicaciones conocidas de tu ordenador con tu confirmación.'),
    Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(
      color:panel,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF29445A))),
      child:Row(children:[
        Icon(isWindowsHost?Icons.desktop_windows_rounded:Icons.phone_android_rounded,color:cyan,size:30),
        const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(isWindowsHost?'PC WINDOWS DETECTADO':'MODO NO WINDOWS',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12)),
          const SizedBox(height:4),
          Text(isWindowsHost?'Las acciones se ejecutarán en este ordenador.':'Para controlar el PC, ejecuta la versión de escritorio de J.A.R.V.I.S. en Windows.',style:const TextStyle(color:muted,fontSize:11)),
        ])),
        Icon(Icons.circle,size:8,color:isWindowsHost?green:muted),
      ]),
    ),
    const SizedBox(height:20),
    const Text('APLICACIONES DISPONIBLES',style:TextStyle(color:muted,fontSize:10,letterSpacing:1.8)),
    const SizedBox(height:10),
    if(!isWindowsHost) empty(Icons.desktop_access_disabled,'Control local no disponible','Este módulo solo funciona al ejecutar J.A.R.V.I.S. como aplicación de Windows.')
    else Wrap(spacing:10,runSpacing:10,children:[
      _windowsActionCard('Bloc de notas','Escribir y editar texto.',Icons.edit_note_rounded,()=>runWindowsAction('Bloc de notas','notepad.exe')),
      _windowsActionCard('Calculadora','Realizar cálculos.',Icons.calculate_outlined,()=>runWindowsAction('Calculadora','calc.exe')),
      _windowsActionCard('Explorador de archivos','Consultar tus carpetas.',Icons.folder_open_outlined,()=>runWindowsAction('Explorador de archivos','explorer.exe')),
      _windowsActionCard('Paint','Abrir el editor de imágenes.',Icons.brush_outlined,()=>runWindowsAction('Paint','mspaint.exe')),
      _windowsActionCard('Administrador de tareas','Consultar procesos y rendimiento.',Icons.monitor_heart_outlined,()=>runWindowsAction('Administrador de tareas','taskmgr.exe')),
    ]),
    const SizedBox(height:18),
    const Card(color:Color(0xFF101A29),child:Padding(padding:EdgeInsets.all(14),child:Text('Seguridad: J.A.R.V.I.S. solo puede iniciar las aplicaciones incluidas en esta lista. No ejecuta comandos escritos libremente, no modifica archivos y pide confirmación antes de cada apertura.',style:TextStyle(color:muted,fontSize:11,height:1.5)))),
  ]));

  Widget _windowsActionCard(String title,String subtitle,IconData icon,VoidCallback onTap)=>SizedBox(
    width:220,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(13),child:Container(
      padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(13),border:Border.all(color:const Color(0xFF29445A))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Icon(icon,color:cyan,size:27),const SizedBox(height:14),
        Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:13)),
        const SizedBox(height:5),Text(subtitle,style:const TextStyle(color:muted,fontSize:10)),
        const SizedBox(height:12),const Row(children:[Text('ABRIR',style:TextStyle(color:cyan,fontSize:9,letterSpacing:1.5)),SizedBox(width:5),Icon(Icons.arrow_forward_rounded,color:cyan,size:13)]),
      ]),
    )),
  );

  Widget notesPage()=>page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    heading('Notas','Guarda ideas e información importante.'),addButton('Nueva nota',()=>editNote()),const SizedBox(height:15),
    if(notes.isEmpty)empty(Icons.note_add_outlined,'Todavía no hay notas','Crea tu primera nota para empezar.')
    else ...notes.map((n)=>entryCard('${n['title']}','${n['body']??''}','Actualizada: ${dateLabel(DateTime.tryParse('${n['updated']}')??DateTime.now())}',()=>editNote(note:n),()=>remove(notes,n,'jarvis_notes','Nota eliminada'))),
  ]));
  Widget entryCard(String title,String body,String meta,VoidCallback edit,VoidCallback delete)=>Container(margin:const EdgeInsets.only(bottom:9),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0xFF1B3043))),child:Row(children:[
    const Icon(Icons.sticky_note_2_outlined,color:cyan),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12)),if(body.isNotEmpty)Text(body,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:muted,fontSize:10)),Text(meta,style:const TextStyle(color:muted,fontSize:9)),
    ])),IconButton(onPressed:edit,icon:const Icon(Icons.edit_outlined,color:cyan,size:18)),IconButton(onPressed:delete,icon:const Icon(Icons.delete_outline,color:Colors.redAccent,size:18)),
  ]));

  Future<void> editNote({Map<String,dynamic>? note}) async {
    final t=TextEditingController(text:'${note?['title']??''}'), b=TextEditingController(text:'${note?['body']??''}');
    final result=await showDialog<List<String>>(context:context,builder:(c)=>AlertDialog(backgroundColor:panel,title:Text(note==null?'Nueva nota':'Editar nota'),content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:t,autofocus:true,maxLength:80,decoration:const InputDecoration(labelText:'Título')),
      TextField(controller:b,minLines:4,maxLines:7,decoration:const InputDecoration(labelText:'Contenido')),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancelar')),FilledButton(onPressed:()=>t.text.trim().isEmpty?null:Navigator.pop(c,[t.text.trim(),b.text.trim()]),child:const Text('Guardar'))]));
    t.dispose();b.dispose();if(result==null)return;
    final now=DateTime.now().toIso8601String();
    setState((){if(note==null){notes.insert(0,{'title':result[0],'body':result[1],'updated':now});}else{note['title']=result[0];note['body']=result[1];note['updated']=now;}});
    await save('jarvis_notes',notes);await log(note==null?'Nota creada':'Nota editada',result[0]);
  }

  Widget tasksPage()=>page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    heading('Tareas','Organiza lo que tienes pendiente.'),addButton('Nueva tarea',()=>editTask()),const SizedBox(height:15),
    if(tasks.isEmpty)empty(Icons.task_alt,'Todo despejado','Añade una tarea cuando tengas algo que hacer.')
    else ...tasks.map((task)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(11),border:Border.all(color:const Color(0xFF1B3043))),child:Row(children:[
      Checkbox(value:task['done']==true,activeColor:cyan,onChanged:(v)async{setState(()=>task['done']=v??false);await save('jarvis_tasks',tasks);await log(v==true?'Tarea completada':'Tarea reabierta','${task['title']}');}),
      Expanded(child:InkWell(onTap:()=>editTask(task:task),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${task['title']}',style:TextStyle(fontSize:12,fontWeight:FontWeight.bold,decoration:task['done']==true?TextDecoration.lineThrough:null,color:task['done']==true?muted:Colors.white)),
        Text('${task['priority']??'Normal'}${task['due']==null?'':' • ${dateLabel(DateTime.parse(task['due']))}'}',style:const TextStyle(color:muted,fontSize:10)),
      ]))),
      IconButton(onPressed:()=>editTask(task:task),icon:const Icon(Icons.edit_outlined,color:cyan,size:17)),
      IconButton(onPressed:()=>remove(tasks,task,'jarvis_tasks','Tarea eliminada'),icon:const Icon(Icons.delete_outline,color:Colors.redAccent,size:18)),
    ]))),
  ]));

  Future<void> editTask({Map<String,dynamic>? task}) async {
    final t=TextEditingController(text:'${task?['title']??''}');
    String priority='${task?['priority']??'Normal'}';DateTime? due=DateTime.tryParse('${task?['due']??''}');
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,ds)=>AlertDialog(backgroundColor:panel,title:Text(task==null?'Nueva tarea':'Editar tarea'),content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:t,autofocus:true,maxLength:100,decoration:const InputDecoration(labelText:'Tarea')),
      DropdownButtonFormField<String>(value:priority,decoration:const InputDecoration(labelText:'Prioridad'),items:['Baja','Normal','Alta'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>ds(()=>priority=v??'Normal')),
      Row(children:[Expanded(child:Text(due==null?'Sin fecha límite':'Fecha: ${dateLabel(due!)}',style:const TextStyle(color:muted,fontSize:11))),TextButton(onPressed:()async{final d=await showDatePicker(context:c,initialDate:due??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)ds(()=>due=d);},child:const Text('Elegir fecha')),if(due!=null)IconButton(onPressed:()=>ds(()=>due=null),icon:const Icon(Icons.close,size:16))]),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancelar')),FilledButton(onPressed:()=>t.text.trim().isEmpty?null:Navigator.pop(c,{'title':t.text.trim(),'priority':priority,'due':due?.toIso8601String()}),child:const Text('Guardar'))])));
    t.dispose();if(result==null)return;
    setState((){if(task==null){tasks.insert(0,{...result,'done':false});}else{task.addAll(result);}});
    await save('jarvis_tasks',tasks);await log(task==null?'Tarea creada':'Tarea editada','${result['title']}');
  }

  Widget calendarPage(){
    final first=DateTime(month.year,month.month,1),count=DateTime(month.year,month.month+1,0).day,offset=first.weekday-1;
    final dayEvents=events.where((e){final d=DateTime.tryParse('${e['date']}');return d!=null&&sameDay(d,selectedDay);}).toList();
    return page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      heading('Calendario','Consulta tus fechas y organiza eventos.'),
      Row(children:[
        IconButton(onPressed:()=>setState(()=>month=DateTime(month.year,month.month-1)),icon:const Icon(Icons.chevron_left,color:cyan)),
        Expanded(child:Text('${monthName(month.month)} ${month.year}',textAlign:TextAlign.center,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold))),
        IconButton(onPressed:()=>setState(()=>month=DateTime(month.year,month.month+1)),icon:const Icon(Icons.chevron_right,color:cyan)),
      ]),
      Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF1B3043))),child:Column(children:[
        Row(children:['L','M','X','J','V','S','D'].map((d)=>Expanded(child:Center(child:Padding(padding:const EdgeInsets.all(8),child:Text(d,style:const TextStyle(color:muted,fontSize:11)))))).toList()),
        GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:offset+count,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:7,mainAxisSpacing:4,crossAxisSpacing:4),itemBuilder:(c,i){
          if(i<offset)return const SizedBox.shrink();final day=i-offset+1,d=DateTime(month.year,month.month,day),isSelected=sameDay(d,selectedDay);
          final has=events.any((e){final x=DateTime.tryParse('${e['date']}');return x!=null&&sameDay(x,d);});
          return InkWell(borderRadius:BorderRadius.circular(8),onTap:()=>setState(()=>selectedDay=d),child:Container(decoration:BoxDecoration(color:isSelected?cyan.withValues(alpha:.18):null,border: isSelected?Border.all(color:cyan):null,borderRadius:BorderRadius.circular(8)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            Text('$day',style:TextStyle(color:isSelected?cyan:Colors.white,fontWeight:isSelected?FontWeight.bold:null,fontSize:12)),
            if(has)Container(width:4,height:4,decoration:const BoxDecoration(color:green,shape:BoxShape.circle)),
          ])));
        }),
      ])),
      const SizedBox(height:18),
      Row(children:[Expanded(child:Text('EVENTOS · ${dateLabel(selectedDay)}',style:const TextStyle(color:muted,fontSize:10,letterSpacing:1.4))),TextButton.icon(onPressed:()=>editEvent(date:selectedDay),icon:const Icon(Icons.add,size:16),label:const Text('Añadir'))]),
      if(dayEvents.isEmpty)empty(Icons.event_available,'No hay eventos este día','Añade uno con el botón superior.')
      else ...dayEvents.map((e)=>entryCard('${e['title']}','${e['notes']??''}','${e['time']??''}',()=>editEvent(event:e),()=>remove(events,e,'jarvis_events','Evento eliminado'))),
    ]));
  }

  Future<void> editEvent({Map<String,dynamic>? event,DateTime? date}) async {
    final t=TextEditingController(text:'${event?['title']??''}'),n=TextEditingController(text:'${event?['notes']??''}');
    DateTime d=DateTime.tryParse('${event?['date']??''}')??date??selectedDay;
    TimeOfDay? time;final old='${event?['time']??''}';if(old.contains(':')){final p=old.split(':');time=TimeOfDay(hour:int.tryParse(p[0])??9,minute:int.tryParse(p[1])??0);}
    final result=await showDialog<Map<String,String>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,ds)=>AlertDialog(backgroundColor:panel,title:Text(event==null?'Nuevo evento':'Editar evento'),content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:t,autofocus:true,decoration:const InputDecoration(labelText:'Evento')),
      TextField(controller:n,maxLines:3,decoration:const InputDecoration(labelText:'Detalles (opcional)')),
      Row(children:[Expanded(child:Text('Fecha: ${dateLabel(d)}',style:const TextStyle(color:muted,fontSize:11))),TextButton(onPressed:()async{final x=await showDatePicker(context:c,initialDate:d,firstDate:DateTime(2020),lastDate:DateTime(2100));if(x!=null)ds(()=>d=x);},child:const Text('Cambiar'))]),
      Row(children:[Expanded(child:Text(time==null?'Sin hora':'Hora: ${time!.format(c)}',style:const TextStyle(color:muted,fontSize:11))),TextButton(onPressed:()async{final x=await showTimePicker(context:c,initialTime:time??const TimeOfDay(hour:9,minute:0));if(x!=null)ds(()=>time=x);},child:const Text('Elegir hora')),if(time!=null)IconButton(onPressed:()=>ds(()=>time=null),icon:const Icon(Icons.close,size:16))]),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancelar')),FilledButton(onPressed:()=>t.text.trim().isEmpty?null:Navigator.pop(c,{'title':t.text.trim(),'notes':n.text.trim(),'date':DateTime(d.year,d.month,d.day).toIso8601String(),'time':time==null?'':'${time!.hour.toString().padLeft(2,'0')}:${time!.minute.toString().padLeft(2,'0')}'}),child:const Text('Guardar'))])));
    t.dispose();n.dispose();if(result==null)return;
    setState((){if(event==null){events.add(result);}else{event.addAll(result);}selectedDay=DateTime.parse(result['date']!);month=DateTime(selectedDay.year,selectedDay.month);});
    await save('jarvis_events',events);await log(event==null?'Evento creado':'Evento editado',result['title']!);
  }

  Future<void> remove(List<Map<String,dynamic>> list,Map<String,dynamic> item,String key,String label) async {
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(backgroundColor:panel,title:Text(label),content:Text('¿Quieres eliminar "${item['title']}"?'),actions:[
      TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Eliminar')),
    ]))??false;
    if(!yes)return;setState(()=>list.remove(item));await save(key,list);await log(label,'${item['title']}');
  }

  Widget historyPage()=>page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    heading('Historial','Actividad reciente de J.A.R.V.I.S.'),
    Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:history.isEmpty?null:()async{setState(()=>history.clear());await save('jarvis_history',history);},icon:const Icon(Icons.delete_outline),label:const Text('Borrar historial'))),
    if(history.isEmpty)empty(Icons.history,'Sin actividad registrada','Las acciones aparecerán aquí.')
    else ...history.map((h)=>ListTile(leading:const Icon(Icons.bolt,color:cyan),title:Text('${h['action']}',style:const TextStyle(fontSize:12)),subtitle:Text('${h['detail']}',style:const TextStyle(color:muted,fontSize:10)),trailing:Text(dateLabel(DateTime.tryParse('${h['at']}')??DateTime.now()),style:const TextStyle(color:muted,fontSize:9)))),
  ]));

  Widget settingsPage()=>page(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    heading('Ajustes','Preferencias de esta instalación.'),
    SwitchListTile(value:compact,title:const Text('Modo compacto'),subtitle:const Text('Reduce los espacios de la interfaz.'),activeColor:cyan,onChanged:(v)async{setState(()=>compact=v);final p=await SharedPreferences.getInstance();await p.setBool('jarvis_compact',v);}),
    SwitchListTile(value:animations,title:const Text('Animaciones'),subtitle:const Text('Preferencia visual guardada.'),activeColor:cyan,onChanged:(v)async{setState(()=>animations=v);final p=await SharedPreferences.getInstance();await p.setBool('jarvis_animations',v);}),
    const SizedBox(height:15),
    const Card(color:panel,child:Padding(padding:EdgeInsets.all(15),child:Text('Los datos se guardan en este dispositivo. Todavía no hay sincronización entre PC y móvil ni copia en la nube.',style:TextStyle(color:muted,fontSize:11,height:1.5)))),
    const SizedBox(height:12),
    OutlinedButton.icon(onPressed:()async{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(backgroundColor:panel,title:const Text('Borrar todos los datos'),content:const Text('Se eliminarán notas, tareas, eventos e historial de este dispositivo.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Borrar'))]))??false;if(!yes)return;setState((){notes.clear();tasks.clear();events.clear();history.clear();});final p=await SharedPreferences.getInstance();for(final k in ['jarvis_notes','jarvis_tasks','jarvis_events','jarvis_history']){await p.remove(k);}},icon:const Icon(Icons.delete_forever_outlined),label:const Text('Borrar todos los datos'),style:OutlinedButton.styleFrom(foregroundColor:Colors.redAccent)),
  ]));

}
