import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

/// Textos en español comunes a las demos de sensores.
abstract final class SensorDemoStrings {
  static const String rateLabel = 'Frecuencia de muestreo';
  static const String retry = 'Reintentar';
  static const String retryHint = 'Reintentar la suscripción al sensor';
  static const String noData = '--';

  static String rate(SamplingRate r) => switch (r) {
    SamplingRate.game => 'Juego (20 ms)',
    SamplingRate.ui => 'Interfaz (66 ms)',
    SamplingRate.normal => 'Normal (200 ms)',
  };
}

/// Selector de las tres frecuencias de muestreo.
class SensorRateSelector extends StatelessWidget {
  const SensorRateSelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final SamplingRate selected;
  final ValueChanged<SamplingRate> onSelected;

  @override
  Widget build(BuildContext context) {
    return DsChipSelector<SamplingRate>(
      label: SensorDemoStrings.rateLabel,
      options: SamplingRate.values,
      selected: selected,
      labelOf: SensorDemoStrings.rate,
      onSelected: onSelected,
    );
  }
}

/// Mensaje de error con botón de reintento.
class SensorErrorBanner extends StatelessWidget {
  const SensorErrorBanner({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DsBanner(
      message: message,
      tone: DsTone.danger,
      actions: [
        Semantics(
          button: true,
          hint: SensorDemoStrings.retryHint,
          child: DsActionButton(
            label: SensorDemoStrings.retry,
            icon: Icons.refresh,
            onPressed: onRetry,
          ),
        ),
      ],
    );
  }
}

/// Fila de valores de ejes X, Y, Z con unidad.
class SensorAxisRow extends StatelessWidget {
  const SensorAxisRow({
    required this.x,
    required this.y,
    required this.z,
    required this.unit,
    super.key,
  });

  /// Valores ya formateados; `null` muestra el marcador de sin datos.
  final String? x;
  final String? y;
  final String? z;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return DsAxisTriplet(
      x: x,
      y: y,
      z: z,
      unit: unit,
      noDataPlaceholder: SensorDemoStrings.noData,
    );
  }
}
