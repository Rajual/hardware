import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/platform/availability_resolver.dart';

/// Detalle diagnóstico devuelto por una sonda de hardware para un componente.
class HardwareProbeDetail extends Equatable {
  const HardwareProbeDetail({
    required this.outcome,
    this.hardwareInfo,
    this.reason,
  });

  /// Resultado de la verificación para `resolveAll`.
  final ProbeOutcome outcome;

  /// Descripción del hardware físico detectado o su estado operativo
  /// (p. ej. `"LSM6DSOTR Accelerometer · STM"` o `"Hardware NFC presente · Desactivado en ajustes"`).
  final String? hardwareInfo;

  /// Motivo veraz cuando [outcome] no es [ProbeOutcome.ok]
  /// (p. ej. `"Este dispositivo no cuenta con sensor barométrico (presión)."`).
  final String? reason;

  @override
  List<Object?> get props => [outcome, hardwareInfo, reason];
}

/// Contrato para inspeccionar en lote el hardware físico del dispositivo.
abstract interface class DeviceHardwareProbe {
  Future<Map<ComponentId, HardwareProbeDetail>> probeAll();
}

/// Sonda nativa mediante `MethodChannel('hardware/probes')`.
///
/// Consulta el sistema operativo (Android `SensorManager`, `PackageManager`,
/// `CameraManager`, `BiometricManager`, `NfcAdapter`, `BluetoothManager`, etc.;
/// iOS `CoreMotion`, `CoreNFC`, `LocalAuthentication`, `AVFoundation`, etc.)
/// sin solicitar ningún permiso en tiempo de ejecución ni acceder a la red.
///
/// Si el canal no está registrado en la plataforma actual (`MissingPluginException`,
/// p. ej. en escritorio, Web o pruebas de widgets sin motor nativo), devuelve un
/// mapa vacío para que `resolveAll` conserve el comportamiento de la matriz y
/// las sondas de feature.
class NativeDeviceHardwareProbe implements DeviceHardwareProbe {
  const NativeDeviceHardwareProbe({
    MethodChannel? channel,
    this.timeout = availabilityTimeout,
  }) : _channel = channel ?? defaultChannel;

  static const MethodChannel defaultChannel = MethodChannel('hardware/probes');

  final MethodChannel _channel;
  final Duration timeout;

  @override
  Future<Map<ComponentId, HardwareProbeDetail>> probeAll() async {
    try {
      final raw = await _channel
          .invokeMapMethod<String, dynamic>('probeAll')
          .timeout(timeout);
      if (raw == null || raw.isEmpty) return const {};
      return parseHardwareProbeMap(raw);
    } on MissingPluginException {
      return const {};
    } on TimeoutException {
      return const {};
    } on Object {
      return const {};
    }
  }
}

/// Convierte la respuesta cruda del canal `hardware/probes` en un mapa tipado.
Map<ComponentId, HardwareProbeDetail> parseHardwareProbeMap(
  Map<String, dynamic> raw,
) {
  final byName = <String, ComponentId>{
    for (final id in ComponentId.values) id.name: id,
  };
  final result = <ComponentId, HardwareProbeDetail>{};

  raw.forEach((key, value) {
    final id = byName[key];
    if (id == null || value is! Map) return;
    final present = value['present'];
    if (present is! bool) return;
    final infoRaw = value['info'];
    final reasonRaw = value['reason'];
    final info = infoRaw is String && infoRaw.trim().isNotEmpty
        ? infoRaw.trim()
        : null;
    final reason = reasonRaw is String && reasonRaw.trim().isNotEmpty
        ? reasonRaw.trim()
        : null;

    result[id] = HardwareProbeDetail(
      outcome: present ? ProbeOutcome.ok : ProbeOutcome.noHardware,
      hardwareInfo: info,
      reason: present
          ? null
          : (reason ??
                'Este dispositivo no cuenta con este componente de hardware.'),
    );
  });

  return result;
}
