# Módulo de Audio (`audio`)

Módulo autocontenido para grabación y reproducción de audio, medición en tiempo real del nivel de amplitud en decibelios (dB) y gestión rigurosa del ciclo de vida y limpieza de archivos temporales.

## Capacidades de Hardware
- Grabación de audio mediante el plugin `record` con frecuencia de muestreo de amplitud >= 5 lecturas/s.
- Reproducción de audio grabaciones con control de estado (reproducir, pausar, detener) vía `audioplayers`.
- Límite automático de duración de grabación de 5 minutos para evitar saturación de memoria/disco.
- Cierre y liberación estricta en menos de 500 ms con borrado inmediato de todos los archivos generados en almacenamiento temporal.
- Flujo de permisos con `PermissionGateway` (micrófono) y fallback sin cuelgues ante errores de plataforma.

## Estructura del Feature
```
lib/features/audio/
├── domain/
│   ├── audio_recorder_service.dart
│   └── audio_player_service.dart
├── data/
│   ├── audio_temp_files.dart
│   ├── real_audio_recorder_service.dart
│   └── real_audio_player_service.dart
├── presentation/
│   ├── bloc/
│   │   ├── audio_bloc.dart
│   │   ├── audio_event.dart
│   │   └── audio_state.dart
│   └── view/
│       └── audio_view.dart
├── theory/
│   └── audio_theory.dart
├── platform/
│   ├── android/AndroidManifest.fragment.xml
│   └── ios/Info.plist.fragment
├── audio_feature.dart
└── README.md
```

## Portabilidad hacia otro proyecto
1. Copiar la carpeta `lib/features/audio/` a tu proyecto.
2. Asegurar que las dependencias `record`, `audioplayers`, `path_provider`, `flutter_bloc`, `bloc_concurrency`, `get_it`, `fpdart` y el núcleo compartido (`lib/shared/`, `lib/core/`) estén presentes en `pubspec.yaml`.
3. Agregar las declaraciones de permisos de `platform/` en `AndroidManifest.xml` e `Info.plist`.
4. Registrar `audioFeature` en el catálogo de features.
