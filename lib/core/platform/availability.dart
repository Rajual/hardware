import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:hardware/core/foundation/component_id.dart';

/// Disponibilidad de un componente de hardware en la plataforma actual.
enum Availability { available, unsupported }

/// Una demo se puede abrir solo si el componente está disponible.
bool canOpenDemo(Availability availability) =>
    availability == Availability.available;

/// Motivo (no vacío) por el que una demo no se abre; `null` si se puede abrir.
String? demoBlockedReason(Availability availability) =>
    canOpenDemo(availability)
        ? null
        : 'Componente no soportado en esta plataforma';

/// Texto corto de disponibilidad.
String availabilityText(Availability availability) => switch (availability) {
  Availability.available => 'Disponible',
  Availability.unsupported => 'No soportado',
};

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

/// Resultado de la verificación de hardware en tiempo de ejecución.
enum ProbeOutcome { ok, noHardware, threw, timedOut }

/// Plazo máximo por componente (Requisitos 2.3 y 2.4).
const Duration availabilityTimeout = Duration(seconds: 3);

/// Función pura de resolución (Requisitos 2.4 y 2.5).
///
/// - Sonda distinta de `ok` o matriz "no soportado": `unsupported`.
/// - En los demás casos se conserva el valor de la matriz.
Availability resolve({
  required Availability matrixValue,
  required ProbeOutcome probe,
}) {
  if (probe != ProbeOutcome.ok || matrixValue == Availability.unsupported) {
    return Availability.unsupported;
  }
  return matrixValue;
}

/// Sonda de hardware de un componente.
typedef HardwareProbe = Future<ProbeOutcome> Function();

/// Resuelve la disponibilidad de todos los componentes.
///
/// Cada componente se evalúa en su propio `Future` con `timeout`; una sonda
/// que lanza o excede el plazo solo afecta a su componente. Los componentes
/// sin sonda se tratan como `ProbeOutcome.ok`.
Future<Map<ComponentId, Availability>> resolveAll({
  required AppPlatform platform,
  Map<ComponentId, HardwareProbe> probes = const {},
  Duration timeout = availabilityTimeout,
  Map<ComponentId, Map<AppPlatform, Availability>> matrix = const {},
}) async {
  Future<MapEntry<ComponentId, Availability>> one(ComponentId id) async {
    final matrixValue = matrix[id]?[platform] ?? Availability.unsupported;
    final probe = probes[id];
    var outcome = ProbeOutcome.ok;
    if (probe != null) {
      try {
        outcome = await probe().timeout(timeout);
      } on TimeoutException {
        outcome = ProbeOutcome.timedOut;
      } catch (_) {
        outcome = ProbeOutcome.threw;
      }
    }
    return MapEntry(id, resolve(matrixValue: matrixValue, probe: outcome));
  }

  final entries = await Future.wait(
    ComponentId.values.map(one),
    eagerError: false,
  );
  return Map.fromEntries(entries);
}
