import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic cameraTheoryTopic = TheoryTopic(
  id: 'camera',
  title: 'Cámara y captura multimedia',
  summary:
      'El acceso a las cámaras físicas del dispositivo requiere inicializar un '
      'CameraController sobre una lente disponible (trasera o frontal), '
      'configurar la resolución, el modo de flash y los niveles de zoom, y '
      'liberar siempre el controlador al salir o pasar a segundo plano. '
      'Los archivos capturados se almacenan únicamente en el directorio '
      'temporal de la aplicación para proteger la privacidad y facilitar su '
      'purga controlada.',
  codeSnippet:
      'final cameras = await availableCameras();\n'
      'final controller = CameraController(\n'
      '  cameras.first,\n'
      '  ResolutionPreset.medium,\n'
      '  enableAudio: false,\n'
      ');\n'
      'await controller.initialize();\n'
      'final photo = await controller.takePicture();',
  relatedDemo: ComponentId.camera,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'camera: ^0.12.0+1, image_picker: ^1.2.2, path_provider: ^2.1.5, permission_handler: 12.0.1',
    androidConfig: 'AndroidManifest.xml: CAMERA y uses-feature android.hardware.camera (required=false).',
    iosConfig: 'Info.plist: NSCameraUsageDescription. Podfile: PERMISSION_CAMERA=1.',
    desktopOrWebNotes: 'macOS: com.apple.security.device.camera en entitlements.',
    keyFiles: [
      'lib/features/camera/data/real_camera_service.dart',
      'lib/features/camera/platform/android/AndroidManifest.fragment.xml',
      'lib/features/camera/README.md',
    ],
  ),
);

const TheoryTopic permissionFlowTheoryTopic = TheoryTopic(
  id: 'permission_flow',
  title: 'Flujo de permisos',
  summary:
      'Un buen flujo de permisos solicita el acceso en el momento en que '
      'se necesita, no al abrir la aplicación. Primero se consulta el '
      'estado actual. Si es denegado, se muestra una justificación en '
      'español que explica para qué se usará el permiso y se vuelve a '
      'preguntar. Si está bloqueado de forma permanente, o restringido '
      'por el sistema, solo queda guiar al usuario a los ajustes. '
      'Mientras el permiso no esté concedido, la demo no inicia la '
      'captura ni la lectura. Conviene pedir siempre el nivel mínimo, por '
      'ejemplo ubicación mientras se usa la app en lugar de ubicación en '
      'segundo plano.',
  codeSnippet:
      'Future<PermissionState> ensure(Permission permission) async {\n'
      '  var status = await permission.status;\n'
      '  if (status.isDenied) {\n'
      '    status = await permission.request();\n'
      '  }\n'
      '  if (status.isPermanentlyDenied) {\n'
      '    await openAppSettings();\n'
      '  }\n'
      '  return mapStatus(status);\n'
      '}',
  relatedDemo: ComponentId.camera,
);

const CodeInsight cameraCodeInsight = CodeInsight(
  id: 'camera',
  sourcePath: 'lib/features/camera/data/real_camera_service.dart',
  snippet: r'''
  @override
  Future<Result<List<CameraLens>>> availableLenses() => _run(() async {
    final cams = await _loadCameras();
    return cams.map((c) => _toLens(c.lensDirection)).toSet().toList();
  });''',
  summaryLabel: 'Código que descubre las lentes de cámara disponibles y las mapea al dominio',
  relatedDemo: ComponentId.camera,
);
