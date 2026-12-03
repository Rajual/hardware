import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/components/ds_focus_ring.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';
import 'package:hardware/features/home/presentation/home_strings.dart';

/// Tarjeta minimalista de un componente del menú principal.
class HardwareCard extends StatelessWidget {
  const HardwareCard({required this.model, required this.onTap, super.key});

  final HardwareCardModel model;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final available = model.availability == Availability.available;
    return _CatalogCardSurface(
      title: model.name,
      subtitle: componentSubtitle(model.id),
      icon: componentIcon(model.id),
      availabilityLabel: availabilityText(model.availability),
      available: available,
      permissionLabel: permissionText(model.permission),
      semanticLabel: cardLabel(model),
      inkWellKey: ValueKey('card_${model.id.name}'),
      hardwareInfo: model.hardwareInfo,
      blockedMessage: model.blockedReason ?? HomeStrings.unsupportedMessage,
      blockedMessageKey: ValueKey('card_blocked_reason_${model.id.name}'),
      errorMessage: model.error,
      onTap: onTap,
    );
  }
}

class _CatalogCardSurface extends StatelessWidget {
  const _CatalogCardSurface({
    required this.title,
    required this.icon,
    required this.availabilityLabel,
    required this.available,
    required this.permissionLabel,
    required this.semanticLabel,
    required this.onTap,
    this.subtitle,
    this.inkWellKey,
    this.hardwareInfo,
    this.blockedMessage,
    this.blockedMessageKey,
    this.errorMessage,
  });

  final String title;
  final IconData icon;
  final String availabilityLabel;
  final bool available;
  final String permissionLabel;
  final String semanticLabel;
  final VoidCallback onTap;
  final String? subtitle;
  final Key? inkWellKey;
  final String? hardwareInfo;
  final String? blockedMessage;
  final Key? blockedMessageKey;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    final unsupported = !available;

    return Semantics(
      container: true,
      button: true,
      enabled: available,
      label: semanticLabel,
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
            elevation: 0,
            color: ds.highContrast ? scheme.surfaceContainerHighest : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: ds.highContrast
                    ? ds.subtleBorder
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: InkWell(
              key: inkWellKey,
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: DsSpacing.minTouchTarget,
                  minHeight: DsSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          DsIconBox(icon: icon, muted: unsupported, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: unsupported
                                            ? scheme.onSurface.withValues(
                                                alpha: 0.65,
                                              )
                                            : scheme.onSurface,
                                      ),
                                ),
                                if (hardwareInfo != null || subtitle != null)
                                  Text(
                                    hardwareInfo ?? subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 13,
                                          color: scheme.onSurface.withValues(
                                            alpha: 0.65,
                                          ),
                                        ),
                                  ),
                                const SizedBox(height: 2),
                                Text(
                                  permissionLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: scheme.onSurface.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          DsBadge(
                            label: availabilityLabel,
                            tone: available ? DsTone.info : DsTone.neutral,
                          ),
                        ],
                      ),
                      if (unsupported && blockedMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          blockedMessage!,
                          key: blockedMessageKey,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                      if (errorMessage != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          errorMessage!,
                          style: TextStyle(
                            fontSize: 12,
                            color: ds.dangerFg,
                          ),
                        ),
                      ],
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
