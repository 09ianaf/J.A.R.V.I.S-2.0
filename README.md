## Vista web

La interfaz visual de J.A.R.V.I.S. está publicada en GitHub Pages: https://09ianaf.github.io/J.A.R.V.I.S-2.0/

La web incluye navegación, panel de control, conversación de demostración, dispositivos, herramientas, historial y ajustes. Las funciones de organización de la aplicación Flutter guardan notas, tareas, eventos e historial localmente en el dispositivo. La interfaz web de GitHub Pages es una demostración independiente; todavía no sincroniza datos con la aplicación Flutter.

---

# J.A.R.V.I.S. 2.0

Asistente personal multiplataforma para **Windows y Android**. Esta versión incluye un núcleo Flutter funcional para Windows y Android: notas, tareas, calendario, historial y preferencias con almacenamiento local. El módulo inicial de control de Windows permite abrir aplicaciones conocidas mediante una lista cerrada y confirmación por acción. Las integraciones externas y la IA se incorporarán en fases posteriores.

## Estado de esta versión

- [x] Estructura inicial Flutter (Dart).
- [x] Interfaz futurista adaptable a escritorio y móvil.
- [x] Navegación entre Inicio, Conversación, Dispositivos, Herramientas, Historial y Ajustes.
- [x] Panel de módulos y estado de integración.
- [ ] Motor de IA y conversación real.
- [x] Núcleo local de organización con notas, tareas, calendario e historial.
- [x] Persistencia local multiplataforma mediante SharedPreferences.
- [x] Preferencias básicas guardadas en el dispositivo.
- [ ] Memoria contextual inteligente (se deja para la fase final).
- [ ] Voz y permisos de micrófono.
- [ ] Integraciones con calendario, correo y Spotify.
- [ ] Comunicación segura entre Windows y Android.
- [x] Acciones locales limitadas a una lista permitida y con confirmación explícita.
- [x] Módulo Windows para abrir Bloc de notas, Calculadora, Explorador, Paint y Administrador de tareas (solo en la app de escritorio).

**Importante:** los módulos que aparecen como pendientes son marcadores visuales. No ejecutan todavía las funciones anunciadas.

## Requisitos

- Flutter SDK estable.
- Android SDK para compilar Android.
- Windows y Visual Studio con la carga de trabajo de escritorio de C++ para compilar Windows.

## Preparar plataformas y ejecutar

El repositorio contiene el código compartido Flutter. Para generar los proyectos nativos Android y Windows en un equipo con Flutter instalado, ejecuta desde la raíz:

```bash
flutter create --platforms=android,windows .
flutter pub get
flutter run
```

Para Android:

```bash
flutter run -d android
```

Para Windows (desde Windows):

```bash
flutter run -d windows
```

## Compilar

```bash
flutter build apk --release
flutter build windows --release
```

## Principios del proyecto

1. Priorizar opciones gratuitas y explicar sus límites reales.
2. No incluir claves secretas en el cliente ni en GitHub.
3. Pedir permisos explícitos para cámara, micrófono, pantalla y archivos.
4. Solicitar confirmación antes de acciones sensibles o remotas.
5. Mostrar claramente qué módulos están conectados y cuáles siguen pendientes.
6. Construir y probar cada módulo antes de darlo por terminado.

## Arquitectura prevista

- **Aplicación Flutter:** interfaz compartida para Windows y Android.
- **Núcleo:** coordinación de conversación, contexto y herramientas.
- **Servicios:** integraciones externas mediante interfaces sustituibles.
- **Persistencia:** almacenamiento local y remoto con controles de acceso.
- **Dispositivos:** vinculación segura y revocable entre equipos.

No se garantiza IA ilimitada sin coste: cualquier proveedor gratuito puede imponer cuotas, límites o cambios de condiciones.


## Control inicial de Windows

El apartado **Windows** solo ejecuta acciones cuando J.A.R.V.I.S. se inicia como aplicación de escritorio en Windows. En esta primera fase puede abrir Bloc de notas, Calculadora, Explorador de archivos, Paint y Administrador de tareas. Cada apertura requiere confirmación. No hay ejecución de comandos arbitrarios ni control remoto desde la web de GitHub Pages.
