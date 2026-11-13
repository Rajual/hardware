import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/entities/sampling_rate.dart';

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

/// Selector de las tres frecuencias de muestreo (Req. 7.2).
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          SensorDemoStrings.rateLabel,
          style: TextStyle(fontSize: kMinFontSize),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in SamplingRate.values)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: ChoiceChip(
                  label: Text(
                    SensorDemoStrings.rate(r),
                    style: const TextStyle(fontSize: kMinFontSize),
                  ),
                  selected: r == selected,
                  onSelected: (_) => onSelected(r),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Mensaje de error con botón de reintento (Req. 7.12).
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
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              hint: SensorDemoStrings.retryHint,
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(SensorDemoStrings.retry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila de valores de ejes X, Y, Z con unidad (Req. 7.3, 7.4).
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
    String fmt(String axis, String? v) =>
        '$axis: ${v ?? SensorDemoStrings.noData} $unit';
    final style = Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontSize: kMinFontSize + 2);
    return Semantics(
      label: '${fmt('X', x)}, ${fmt('Y', y)}, ${fmt('Z', z)}',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 16,
        runSpacing: 8,
        children: [
          Text(fmt('X', x), style: style),
          Text(fmt('Y', y), style: style),
          Text(fmt('Z', z), style: style),
        ],
      ),
    );
  }
}
