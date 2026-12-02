import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Molécula M9: Estado vacío técnico con caja de ícono mecanizada,
/// mensaje y acción opcional (Stitch MOL·09).
class DsEmptyState extends StatelessWidget {
  const DsEmptyState({
    required this.message,
    this.icon = Icons.hourglass_empty_rounded,
    this.action,
    super.key,
  });

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DsSpacing.lg),
      decoration: BoxDecoration(
        color: ds.highContrast ? ds.neutralBg : const Color(0xFFF8FAFC),
        borderRadius: DsRadius.lgAll,
        border: Border.all(
          color: ds.subtleBorder,
          width: ds.highContrast ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DsIconBox(icon: icon, muted: true, size: 48, iconSize: 24),
          const SizedBox(height: DsSpacing.sm + 2),
          Text(
            message,
            textAlign: TextAlign.center,
            style: DsTypography.bodyMuted(context),
          ),
          if (action != null) ...[
            const SizedBox(height: DsSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}
