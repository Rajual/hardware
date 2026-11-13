import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Plataformas soportadas por la Showcase_App.
enum AppPlatform { android, ios, web, macos, windows, linux }

/// Determina la plataforma actual (Requisito 2.1).
///
/// Recibe los parámetros de forma explícita para poder probarla sin depender
/// de `kIsWeb` ni de `defaultTargetPlatform`. Siempre devuelve uno de los seis
/// valores; `fuchsia` (no soportada) se trata como Linux.
AppPlatform currentPlatform({
  required bool isWeb,
  required TargetPlatform target,
}) {
  if (isWeb) return AppPlatform.web;
  switch (target) {
    case TargetPlatform.android:
      return AppPlatform.android;
    case TargetPlatform.iOS:
      return AppPlatform.ios;
    case TargetPlatform.macOS:
      return AppPlatform.macos;
    case TargetPlatform.windows:
      return AppPlatform.windows;
    case TargetPlatform.linux:
    case TargetPlatform.fuchsia:
      return AppPlatform.linux;
  }
}

/// Plataforma del entorno de ejecución actual.
AppPlatform detectCurrentPlatform() =>
    currentPlatform(isWeb: kIsWeb, target: defaultTargetPlatform);
