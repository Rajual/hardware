import 'package:flutter/material.dart';

/// Textos en español del Dialogo_Justificacion.
abstract final class DialogoJustificacionStrings {
  static const String title = 'Permiso necesario';
  static const String accept = 'Aceptar';
  static const String reject = 'Rechazar';
}

/// Diálogo que explica el motivo de un permiso antes de solicitarlo al
/// sistema (Req. 12.2). Reutilizable por todas las demos.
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
    return AlertDialog(
      title: const Text(DialogoJustificacionStrings.title),
      content: Text(reason),
      actions: [
        TextButton(
          onPressed: onReject ?? () => Navigator.of(context).pop(false),
          child: const Text(DialogoJustificacionStrings.reject),
        ),
        FilledButton(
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
