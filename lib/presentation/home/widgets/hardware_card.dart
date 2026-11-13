import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/availability.dart';
import '../../../domain/entities/hardware_card_model.dart';
import '../../../domain/rules/card_rules.dart';
import '../../widgets/focus_ring.dart';
import '../home_strings.dart';

/// Tarjeta de un componente del menú principal (Req. 1.2–1.4, 18.1, 18.2).
///
/// - Etiqueta semántica con nombre, disponibilidad y permiso (≤ 80 caracteres).
/// - Se activa con toque o con Enter; área mínima de 48×48 dp.
/// - Si el componente no está soportado, muestra el motivo en la tarjeta.
class HardwareCard extends StatelessWidget {
  const HardwareCard({required this.model, required this.onTap, super.key});

  final HardwareCardModel model;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unsupported = model.availability == Availability.unsupported;
    final label = cardLabel(model);
    return Semantics(
      container: true,
      button: true,
      enabled: !unsupported,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): onTap,
          const SingleActivator(LogicalKeyboardKey.numpadEnter): onTap,
        },
        child: FocusRing(
          child: Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              key: ValueKey('card_${model.id.name}'),
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            componentIcon(model.id),
                            color: unsupported
                                ? scheme.onSurface.withValues(alpha: 0.6)
                                : scheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              model.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        availabilityText(model.availability),
                        style: const TextStyle(fontSize: kMinFontSize),
                      ),
                      Text(
                        permissionText(model.permission),
                        style: const TextStyle(fontSize: kMinFontSize),
                      ),
                      if (unsupported)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            HomeStrings.unsupportedMessage,
                            style: TextStyle(
                              fontSize: kMinFontSize,
                              color: scheme.error,
                            ),
                          ),
                        ),
                      if (model.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: scheme.error),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  model.error!,
                                  style: TextStyle(
                                    fontSize: kMinFontSize,
                                    color: scheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
