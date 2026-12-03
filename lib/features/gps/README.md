# Feature: GPS / GNSS y Respaldo por IP (`gps`)

Posición satelital continua con precisión configurable, rastro de recorrido (`TrailView`), reto de 20 metros y respaldo aproximado por IP.

- **Plataformas soportadas**: Android, iOS, Web, macOS, Windows
- **Búsqueda rápida en el repositorio**: `[FEATURE: gps]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  geolocator: ^14.0.2
  http: ^1.6.0
  permission_handler: 12.0.1
```

- **Plugin / API**: `geolocator: ^14.0.2`, `http: ^1.6.0`, `permission_handler: 12.0.1`
- **Permisos en runtime**: Solicita `Permission.locationWhenInUse` vía `PermissionGateway` tras consentimiento explícito del usuario.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: gps] Ubicación GNSS y respaldo IP. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-feature android:name="android.hardware.location.gps" android:required="false"/>
</manifest>
```
- **Notas Android**: Declarar `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `INTERNET` y `<uses-feature android.hardware.location.gps android:required="false"/>`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: gps] Descripción de uso de ubicación en primer plano. -->
<dict>
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>Se usa la ubicación mientras la app está abierta para mostrar coordenadas y el nombre de la red Wi-Fi.</string>
</dict>
```

**`ios/Podfile`** (`permission_handler`):
```ruby
# [FEATURE: gps] Macro requerida por permission_handler en ios/Podfile
GCC_PREPROCESSOR_DEFINITIONS += [
  'PERMISSION_LOCATION_WHENINUSE=1',
]
```
- **Notas iOS**: Declarar `NSLocationWhenInUseUsageDescription` en `Info.plist` y habilitar `PERMISSION_LOCATION_WHENINUSE=1` en `ios/Podfile`.

### Desktop / Web
- En macOS habilitar `com.apple.security.personal-information.location` y `network.client` en `DebugProfile.entitlements` y `Release.entitlements`.

> **Nota clave para producción**: En iOS, si olvidas `PERMISSION_LOCATION_WHENINUSE=1` en `ios/Podfile`, `permission_handler` siempre responderá `denied` aunque `Info.plist` esté correcto.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`gps_feature.dart`](gps_feature.dart) |
| Dominio | [`domain/gps_service.dart`](domain/gps_service.dart) |
| Servicio Flutter real | [`data/real_gps_service.dart`](data/real_gps_service.dart) |
| Estado (BLoC) | [`presentation/bloc/gps_bloc.dart`](presentation/bloc/gps_bloc.dart) |
| Vista e interactividad | [`presentation/view/gps_view.dart`](presentation/view/gps_view.dart) |
| Teoría in-app | [`theory/gps_theory.dart`](theory/gps_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/gps/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
