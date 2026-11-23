# Módulo de Cámara (`camera`)

Módulo autocontenido para captura de fotos, grabación de video, selección de lente (frontal/trasera), control de flash y zoom en dispositivos móviles, macOS y Web.

## Capacidades de Hardware
- Inicialización y control del ciclo de vida del sensor de cámara mediante el plugin `camera`.
- Vista previa en tiempo real (`CameraPreview`) con manejo de orientación.
- Captura de fotografía (`takePicture`) y grabación de video (`startVideoRecording`, `stopVideoRecording`).
- Alternancia de lentes disponibles (`CameraLens.front`, `CameraLens.back`).
- Control de modo de flash (`off`, `auto`, `always`, `torch`).
- Control de nivel de zoom lineal dentro de los límites del sensor (`minZoom` a `maxZoom`).
- Limpieza automática de recursos y captura de archivos solo en directorio temporal.
- Manejo estricto de permisos mediante `PermissionGateway` y fallback tipado con `HardwareFailure`.

## Estructura del Feature
```
lib/features/camera/
├── domain/
│   └── camera_service.dart
├── data/
│   └── real_camera_service.dart
├── presentation/
│   ├── bloc/
│   │   ├── camera_bloc.dart
│   │   ├── camera_event.dart
│   │   └── camera_state.dart
│   └── view/
│       └── camera_view.dart
├── theory/
│   └── camera_theory.dart
├── platform/
│   ├── android/AndroidManifest.fragment.xml
│   └── ios/Info.plist.fragment
├── camera_feature.dart
└── README.md
```

## Portabilidad hacia otro proyecto
1. Copiar la carpeta `lib/features/camera/` a tu proyecto.
2. Asegurar que las dependencias `camera`, `flutter_bloc`, `get_it`, `fpdart` y el núcleo compartido (`lib/shared/`, `lib/core/`) estén en el proyecto.
3. Declarar los permisos en `AndroidManifest.xml` e `Info.plist` guiándote con los fragmentos en `platform/`.
4. Registrar el módulo mediante `cameraFeature` en tu catálogo de features.
