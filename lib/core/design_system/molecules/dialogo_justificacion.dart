import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// Textos en español del Dialogo_Justificacion.
abstract final class DialogoJustificacionStrings {
  static const String title = 'Permiso necesario';
  static const String accept = 'Aceptar';
  static const String reject = 'Rechazar';
}

/// Diálogo que explica el motivo de un permiso antes de solicitarlo al
/// sistema (Req. 12.2, Stitch MOL·10). Reutilizable por todas las demos.
class DialogoJustificacion extends StatelessWidget {
  const DialogoJustificacion({
    required this.reason,
    this.onAccept,
    this.onReject,
    super.key,
  });

  /// Motivo del permiso.
  final String reason;

  /// Si es nulo se cierra el diálogo con `true`.
  final VoidCallback? onAccept;

  /// Si es nulo se cierra el diálogo con `false`.
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: DsRadius.lgAll,
        side: BorderSide(
          color: ds.subtleBorder,
          width: ds.highContrast ? 1.5 : 1.0,
        ),
      ),
      title: const Text(DialogoJustificacionStrings.title),
      content: Text(reason),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: DsSpacing.minButtonSize),
          onPressed: onReject ?? () => Navigator.of(context).pop(false),
          child: const Text(DialogoJustificacionStrings.reject),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: DsSpacing.minButtonSize,
            shape: RoundedRectangleBorder(borderRadius: DsRadius.lgAll),
          ),
          onPressed: onAccept ?? () => Navigator.of(context).pop(true),
          child: const Text(DialogoJustificacionStrings.accept),
        ),
      ],
    );
  }
}

/// Muestra el [DialogoJustificacion]; devuelve `true` solo si se acepta.
Future<bool> showDialogoJustificacion(
  BuildContext context, {
  required String reason,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => DialogoJustificacion(reason: reason),
  );
  return result ?? false;
}
