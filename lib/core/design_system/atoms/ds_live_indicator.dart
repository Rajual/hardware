import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/atoms/ds_badge.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';

/// Átomo A7: Indicador visual y semántico de suscripción activa/inactiva
/// (Stitch ATOM·07: punto esmeralda activo / carmesí inactivo).
class DsLiveIndicator extends StatelessWidget {
  const DsLiveIndicator({
    required this.active,
    this.activeLabel = 'Suscripción activa',
    this.inactiveLabel = 'Suscripción inactiva',
    super.key,
  });

  final bool active;
  final String activeLabel;
  final String inactiveLabel;

  @override
  Widget build(BuildContext context) {
    final text = active ? activeLabel : inactiveLabel;
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: DsBadge(
        label: text,
        tone: active ? DsTone.success : DsTone.danger,
        icon: active ? Icons.sensors : Icons.sensors_off,
      ),
    );
  }
}
