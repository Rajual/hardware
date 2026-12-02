import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/components/ds_focus_ring.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';
import 'package:hardware/features/home/presentation/home_strings.dart';

/// Tarjeta de un componente del menú principal (Req. 1.2–1.4, 18.1, 18.2).
class HardwareCard extends StatelessWidget {
  const HardwareCard({required this.model, required this.onTap, super.key});

  final HardwareCardModel model;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final available = model.availability == Availability.available;
    return _CatalogCardSurface(
      title: model.name,
      categoryLabel: componentCategoryEyebrow(model.id),
      subtitle: componentSubtitle(model.id),
      icon: componentIcon(model.id),
      availabilityLabel: availabilityText(model.availability),
      available: available,
      permissionLabel: permissionText(model.permission),
      permissionGranted: model.permission == PermissionState.granted,
      semanticLabel: cardLabel(model),
      inkWellKey: ValueKey('card_${model.id.name}'),
      hardwareInfo: model.hardwareInfo,
      hardwareInfoKey: ValueKey('card_hw_info_${model.id.name}'),
      blockedMessage: model.blockedReason ?? HomeStrings.unsupportedMessage,
      blockedMessageKey: ValueKey('card_blocked_reason_${model.id.name}'),
      errorMessage: model.error,
      onTap: onTap,
    );
  }
}

/// Organismo O2: Tarjeta interactiva de catálogo de hardware (Stitch ORG-03)
/// con caja de ícono mecanizada, chip info monoespaciado, divisor hairline,
/// estado de permiso y callout de bloqueo cuando el sensor no existe en placa.
class _CatalogCardSurface extends StatelessWidget {
  const _CatalogCardSurface({
    required this.title,
    required this.icon,
    required this.availabilityLabel,
    required this.available,
    required this.permissionLabel,
    required this.permissionGranted,
    required this.semanticLabel,
    required this.onTap,
    this.categoryLabel,
    this.subtitle,
    this.inkWellKey,
    this.hardwareInfo,
    this.hardwareInfoKey,
    this.blockedMessage,
    this.blockedMessageKey,
    this.errorMessage,
  });

  final String title;
  final IconData icon;
  final String availabilityLabel;
  final bool available;
  final String permissionLabel;
  final bool permissionGranted;
  final String semanticLabel;
  final VoidCallback onTap;
  final String? categoryLabel;
  final String? subtitle;
  final Key? inkWellKey;
  final String? hardwareInfo;
  final Key? hardwareInfoKey;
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
            child: InkWell(
              key: inkWellKey,
              borderRadius: DsRadius.lgAll,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: DsSpacing.minTouchTarget,
                  minHeight: DsSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: DsSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DsIconBox(icon: icon, muted: unsupported, size: 46),
                          const SizedBox(width: DsSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (categoryLabel != null) ...[
                                  Text(
                                    categoryLabel!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'monospace',
                                      letterSpacing: 0.5,
                                      color: unsupported
                                          ? scheme.onSurface.withValues(
                                              alpha: 0.55,
                                            )
                                          : scheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: DsTypography.cardTitle(context),
                                ),
                                if (subtitle != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: DsTypography.bodyMuted(context),
                                  ),
                                ],
                                if (available && hardwareInfo != null) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: DsSpacing.sm,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ds.highContrast
                                          ? ds.neutralBg
                                          : const Color(0xFFF8FAFC),
                                      borderRadius: DsRadius.smAll,
                                      border: Border.all(
                                        color: ds.subtleBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.memory,
                                          size: 15,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            hardwareInfo!,
                                            key: hardwareInfoKey,
                                            style: TextStyle(
                                              fontSize: kMinFontSize - 2,
                                              fontFamily: 'monospace',
                                              color: scheme.onSurface
                                                  .withValues(alpha: 0.78),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: DsSpacing.sm),
                          DsBadge(
                            label: availabilityLabel,
                            tone: available ? DsTone.success : DsTone.danger,
                            showDot: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: DsSpacing.md),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: ds.subtleBorder.withValues(alpha: 0.75),
                      ),
                      const SizedBox(height: DsSpacing.sm + 2),
                      Row(
                        children: [
                          Icon(
                            permissionGranted
                                ? Icons.verified_user_outlined
                                : Icons.shield_outlined,
                            size: 18,
                            color: permissionGranted
                                ? ds.successFg
                                : scheme.onSurface.withValues(alpha: 0.62),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              permissionLabel,
                              style: TextStyle(
                                fontSize: kMinFontSize,
                                color: scheme.onSurface.withValues(alpha: 0.82),
                              ),
                            ),
                          ),
                          if (available)
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: scheme.onSurface.withValues(alpha: 0.5),
                            ),
                        ],
                      ),
                      if (unsupported && blockedMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: DsSpacing.sm),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(DsSpacing.sm + 2),
                            decoration: BoxDecoration(
                              color: ds.dangerBg,
                              borderRadius: DsRadius.smAll,
                              border: Border.all(color: ds.dangerBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 20,
                                  color: ds.dangerFg,
                                ),
                                const SizedBox(width: DsSpacing.sm),
                                Expanded(
                                  child: Text(
                                    blockedMessage!,
                                    key: blockedMessageKey,
                                    style: TextStyle(
                                      fontSize: kMinFontSize,
                                      color: ds.dangerFg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: DsSpacing.sm),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: scheme.error),
                              const SizedBox(width: DsSpacing.sm),
                              Expanded(
                                child: Text(
                                  errorMessage!,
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
