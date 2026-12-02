import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_action_button.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';

/// Molécula M10: Diálogo modal "Instrumental Nativo" (Stitch MOL·10)
/// con radio 14px, borde hairline 1px y botones de 48 dp.
Future<bool> showDsConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
  bool barrierDismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) {
      final ds = DsSemanticColors.of(ctx);
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: DsRadius.lgAll,
          side: BorderSide(
            color: ds.subtleBorder,
            width: ds.highContrast ? 1.5 : 1.0,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: kMinFontSize + 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(body, style: const TextStyle(fontSize: kMinFontSize)),
        actions: [
          DsActionButton(
            label: cancelLabel,
            variant: DsButtonVariant.secondary,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          DsActionButton(
            label: confirmLabel,
            variant: destructive
                ? DsButtonVariant.destructive
                : DsButtonVariant.primary,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
