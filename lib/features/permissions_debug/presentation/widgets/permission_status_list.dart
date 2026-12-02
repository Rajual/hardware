import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';

/// Elemento de la lista de permisos/estados para [DsPermissionStatusList].
@immutable
class DsPermissionStatusEntry {
  const DsPermissionStatusEntry({
    required this.icon,
    required this.label,
    required this.statusLabel,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String statusLabel;
  final DsTone tone;
}

/// Organismo O7: Tarjeta agrupada con filas de estado de permisos (Stitch ORG-05)
/// con divisores hairline, caja de ícono mecanizada y badge semántico con punto.
class DsPermissionStatusList extends StatelessWidget {
  const DsPermissionStatusList({
    required this.entries,
    this.margin,
    super.key,
  });

  final List<DsPermissionStatusEntry> entries;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    return Card(
      margin: margin,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: ds.subtleBorder.withValues(alpha: 0.8),
              ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DsSpacing.lg,
                vertical: DsSpacing.xs,
              ),
              leading: DsIconBox(
                icon: entries[i].icon,
                tone: entries[i].tone,
                size: 40,
                iconSize: 20,
              ),
              title: Text(
                entries[i].label,
                style: const TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: DsBadge(
                label: entries[i].statusLabel,
                tone: entries[i].tone,
                showDot: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
