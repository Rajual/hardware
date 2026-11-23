import 'dart:async';

import 'package:hardware/core/feature/component_id.dart';

import 'package:hardware/core/platform/availability.dart';
import 'platform_selector.dart';
import 'support_matrix.dart';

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
  Map<ComponentId, Map<AppPlatform, Availability>> matrix = supportMatrix,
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
