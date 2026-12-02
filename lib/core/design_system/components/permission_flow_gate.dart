import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/components/ds_banner.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/platform/bloc/permission_flow_bloc.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

/// Textos en español del bloqueo por permiso.
abstract final class PermissionGateStrings {
  static const String deniedInfo =
      'Permiso denegado: la funcionalidad de esta demo está inhabilitada.';
  static const String retry = 'Volver a solicitar permiso';
  static const String permanentInfo =
      'Permiso denegado permanentemente: actívalo en los ajustes de la '
      'aplicación.';
  static const String openSettings = 'Abrir ajustes';
  static const String restrictedWarning =
      'Permiso restringido o limitado: solo está disponible la funcionalidad '
      'que el sistema autoriza.';
}

/// Envuelve el contenido de una demo con el flujo Just-In-Time (Req. 12).
///
/// Crea un [PermissionFlowBloc] que consulta el estado al abrirse la demo
/// (nunca en el arranque de la app), muestra el [_JustificationDialog],
/// gestiona reintento / ajustes / aviso de restricción y vuelve a consultar al
/// regresar a primer plano. [builder] se invoca cuando la funcionalidad puede
/// usarse (concedido, no requerido, restringido o limitado).
class PermissionFlowGate extends StatefulWidget {
  const PermissionFlowGate({
    required this.gateway,
    required this.permission,
    required this.reason,
    required this.builder,
    this.onReturnToMenu,
    super.key,
  });

  final PermissionGateway gateway;
  final AppPermission permission;

  /// Motivo mostrado en el Dialogo_Justificacion.
  final String reason;

  final Widget Function(BuildContext context, PermissionState state) builder;

  /// Acción al rechazar la justificación. Por defecto `Navigator.maybePop`.
  final VoidCallback? onReturnToMenu;

  @override
  State<PermissionFlowGate> createState() => _PermissionFlowGateState();
}

class _PermissionFlowGateState extends State<PermissionFlowGate> {
  late final PermissionFlowBloc _bloc;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _bloc = PermissionFlowBloc(
      gateway: widget.gateway,
      permission: widget.permission,
    )..add(const PermissionFlowStarted());
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_bloc.isClosed) _bloc.add(const AppResumed());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _showRationale() async {
    final accepted = await _showJustificationDialog(
      context,
      reason: widget.reason,
    );
    if (_bloc.isClosed) return;
    _bloc.add(accepted ? const RationaleAccepted() : const RationaleRejected());
  }

  void _returnToMenu() {
    final callback = widget.onReturnToMenu;
    if (callback != null) {
      callback();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PermissionFlowBloc>.value(
      value: _bloc,
      child: BlocConsumer<PermissionFlowBloc, PermissionFlowState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, state) {
          if (state.status == PermissionFlowStatus.awaitingRationale) {
            _showRationale();
          } else if (state.status == PermissionFlowStatus.returnToMenu) {
            _returnToMenu();
          }
        },
        builder: (context, state) {
          final permissionState = state.permissionState;
          switch (state.status) {
            case PermissionFlowStatus.initial:
            case PermissionFlowStatus.checking:
            case PermissionFlowStatus.awaitingRationale:
            case PermissionFlowStatus.returnToMenu:
              return const Center(child: CircularProgressIndicator());
            case PermissionFlowStatus.granted:
              return widget.builder(
                context,
                permissionState ?? PermissionState.granted,
              );
            case PermissionFlowStatus.restricted:
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Notice(text: PermissionGateStrings.restrictedWarning),
                  Expanded(
                    child: widget.builder(
                      context,
                      permissionState ?? PermissionState.restricted,
                    ),
                  ),
                ],
              );
            case PermissionFlowStatus.denied:
              return _Blocked(
                info: PermissionGateStrings.deniedInfo,
                actionLabel: PermissionGateStrings.retry,
                onAction: () => _bloc.add(const RetryRequested()),
                error: state.settingsError,
              );
            case PermissionFlowStatus.permanentlyDenied:
              return _Blocked(
                info: PermissionGateStrings.permanentInfo,
                actionLabel: PermissionGateStrings.openSettings,
                onAction: () => _bloc.add(const OpenSettingsRequested()),
                error: state.settingsError,
              );
          }
        },
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: DsBanner(
        message: text,
        tone: DsTone.warning,
        icon: Icons.warning_amber,
      ),
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked({
    required this.info,
    required this.actionLabel,
    required this.onAction,
    this.error,
  });

  final String info;
  final String actionLabel;
  final VoidCallback onAction;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(info, textAlign: TextAlign.center),
            if (error != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}

/// Textos en español del Dialogo_Justificacion.
abstract final class _JustificationStrings {
  static const String title = 'Permiso necesario';
  static const String accept = 'Aceptar';
  static const String reject = 'Rechazar';
}

/// Diálogo que explica el motivo de un permiso antes de solicitarlo al
/// sistema (Req. 12.2, Stitch MOL·10). Reutilizable por todas las demos.
class _JustificationDialog extends StatelessWidget {
  const _JustificationDialog({required this.reason});

  /// Motivo del permiso.
  final String reason;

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
      title: const Text(_JustificationStrings.title),
      content: Text(reason),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: DsSpacing.minButtonSize),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(_JustificationStrings.reject),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: DsSpacing.minButtonSize,
            shape: RoundedRectangleBorder(borderRadius: DsRadius.lgAll),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(_JustificationStrings.accept),
        ),
      ],
    );
  }
}

/// Muestra el [_JustificationDialog]; devuelve `true` solo si se acepta.
Future<bool> _showJustificationDialog(
  BuildContext context, {
  required String reason,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _JustificationDialog(reason: reason),
  );
  return result ?? false;
}
