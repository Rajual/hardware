# Módulo de Biometría (`biometrics`)

Módulo autocontenido para consulta de capacidades biométricas y autenticación mediante huella dactilar, Face ID o iris vía `local_auth`.

## Capacidades de Hardware
- Detección de soporte de hardware biométrico y tipos inscritos (`BiometricKind.fingerprint`, `face`, `iris`, etc.).
- Autenticación en el enclave seguro del dispositivo con alternativa mediante PIN/patrón del sistema.
- Política estricta de seguridad: la aplicación únicamente recibe confirmación booleana (`true`/`false`) o un fallo tipado (`HardwareFailure`), jamás datos biométricos.
- Mapeo total de errores de `local_auth` a fallos tipados (`LockedOutFailure`, `CancelledFailure`, `TimeoutFailure`, `NotEnrolledFailure`).

## Estructura del Feature
```
lib/features/biometrics/
├── domain/
│   ├── biometric_capability.dart
│   └── biometric_service.dart
├── data/
│   ├── biometric_error_mapper.dart
│   └── real_biometric_service.dart
├── presentation/
│   ├── bloc/
│   │   ├── biometric_bloc.dart
│   │   ├── biometric_event.dart
│   │   └── biometric_state.dart
│   └── view/
│       └── biometric_view.dart
├── theory/
│   └── biometric_theory.dart
├── platform/
│   ├── android/AndroidManifest.fragment.xml
│   └── ios/Info.plist.fragment
├── biometrics_feature.dart
└── README.md
```

## Portabilidad hacia otro proyecto
1. Copiar la carpeta `lib/features/biometrics/` a tu proyecto.
2. Asegurar que las dependencias `local_auth`, `flutter_bloc`, `get_it`, `fpdart` y el núcleo compartido (`lib/shared/`, `lib/core/`) estén en `pubspec.yaml`.
3. Agregar las declaraciones de permisos de `platform/` en `AndroidManifest.xml` e `Info.plist`.
4. Registrar `biometricsFeature` en el catálogo de features.
