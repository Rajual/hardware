import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_progress_bar.dart';
import 'package:hardware/core/design_system/components/ds_section_card.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Modelo de paso/misión para [DsMissionChecklistCard].
@immutable
class DsMissionItem {
  const DsMissionItem({
    required this.title,
    required this.subtitle,
    required this.done,
    this.itemKey,
    this.progress,
  });

  final String title;
  final String subtitle;
  final bool done;
  final Key? itemKey;
  final double? progress;
}

/// Organismo O4: Tarjeta interactiva de checklist/misiones (Stitch ORG-11)
/// con tiles mecanizados por estado, puntaje `X / N` y barra de progreso.
class DsMissionChecklistCard extends StatelessWidget {
  const DsMissionChecklistCard({
    required this.title,
    required this.missions,
    this.scoreKey,
    this.footer,
    super.key,
  });

  final String title;
  final List<DsMissionItem> missions;
  final Key? scoreKey;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final completed = missions.where((m) => m.done).length;
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    return DsSectionCard(
      title: title,
      trailing: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: DsSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: completed == missions.length ? ds.successBg : ds.infoBg,
          borderRadius: DsRadius.pillAll,
          border: Border.all(
            color: completed == missions.length
                ? ds.successBorder
                : ds.infoBorder,
          ),
        ),
        child: Text(
          '$completed / ${missions.length}',
          key: scoreKey,
          style: TextStyle(
            fontSize: kMinFontSize,
            fontWeight: FontWeight.w700,
            fontFeatures: DsTypography.tabularFigures,
            color: completed == missions.length ? ds.successFg : ds.infoFg,
          ),
        ),
      ),
      footer: footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < missions.length; i++) ...[
            if (i > 0) const SizedBox(height: DsSpacing.sm),
            Container(
              key: missions[i].itemKey,
              padding: const EdgeInsets.all(DsSpacing.md),
              decoration: BoxDecoration(
                color: missions[i].done
                    ? ds.successBg
                    : (ds.highContrast
                          ? ds.neutralBg
                          : const Color(0xFFF8FAFC)),
                borderRadius: DsRadius.mdAll,
                border: Border.all(
                  color: missions[i].done ? ds.successBorder : ds.subtleBorder,
                  width: missions[i].done ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    missions[i].done
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: missions[i].done
                        ? ds.successFg
                        : scheme.onSurface.withValues(alpha: 0.65),
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          missions[i].title,
                          style: TextStyle(
                            fontSize: kMinFontSize,
                            fontWeight: FontWeight.w700,
                            color: missions[i].done
                                ? ds.successFg
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          missions[i].subtitle,
                          style: TextStyle(
                            fontSize: kMinFontSize,
                            color: missions[i].done
                                ? ds.successFg
                                : scheme.onSurface.withValues(alpha: 0.78),
                          ),
                        ),
                        if (missions[i].progress != null &&
                            missions[i].progress! > 0 &&
                            !missions[i].done) ...[
                          const SizedBox(height: 8),
                          DsProgressBar(
                            value: missions[i].progress,
                            minHeight: 6,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
