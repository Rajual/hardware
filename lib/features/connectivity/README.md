# Feature: Conectividad y Red (`connectivity`)

Monitoreo reactivo del transporte activo (Wi-Fi, Celular, Ethernet), resolución de IP local y nombre de red (SSID).

- **Plataformas soportadas**: Android, iOS, Web, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: connectivity]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  connectivity_plus: ^7.3.1
  network_info_plus: ^7.0.0
```

- **Plugin / API**: `connectivity_plus: ^7.3.1`, `network_info_plus: ^7.0.0`
- **Permisos en runtime**: Lectura de enlace no requiere permiso; leer SSID Wi-Fi en móvil requiere ubicación en primer plano.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: connectivity] Estado de enlace de red, Wi-Fi y SSID. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
</manifest>
```
- **Notas Android**: Declarar `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE` (y ubicación si se lee SSID).

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: connectivity] Lectura del SSID Wi-Fi en iOS requiere ubicación en primer plano. -->
<dict>
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>Se usa la ubicación mientras la app está abierta para mostrar coordenadas y el nombre de la red Wi-Fi.</string>
</dict>
```

**`ios/Podfile`** (`permission_handler`):
```ruby
# [FEATURE: connectivity] Macro requerida por permission_handler para leer SSID en iOS
GCC_PREPROCESSOR_DEFINITIONS += [
  'PERMISSION_LOCATION_WHENINUSE=1',
]
```
- **Notas iOS**: Declarar `NSLocationWhenInUseUsageDescription` y `PERMISSION_LOCATION_WHENINUSE=1` en `Podfile` para leer SSID.

### Desktop / Web
- En macOS habilitar `com.apple.security.network.client` en entitlements.

> **Nota clave para producción**: `connectivity_plus` indica tipo de interfaz activa (L2/L3), no garantiza salida real a Internet (un portal cautivo reporta Wi-Fi activo).

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`connectivity_feature.dart`](connectivity_feature.dart) |
| Dominio | [`domain/network_service.dart`](domain/network_service.dart) |
| Servicio Flutter real | [`data/real_network_service.dart`](data/real_network_service.dart) |
| Estado (BLoC) | [`presentation/bloc/network_bloc.dart`](presentation/bloc/network_bloc.dart) |
| Vista e interactividad | [`presentation/view/network_view.dart`](presentation/view/network_view.dart) |
| Teoría in-app | [`theory/connectivity_theory.dart`](theory/connectivity_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/connectivity/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
