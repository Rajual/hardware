import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/permission_state.dart';
import '../../domain/services/permission_gateway.dart';
import 'dialogo_justificacion.dart';
import 'permission_flow_bloc.dart';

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
/// (nunca en el arranque de la app), muestra el [DialogoJustificacion],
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
    final accepted = await showDialogoJustificacion(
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
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        color: scheme.secondaryContainer,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.warning_amber, color: scheme.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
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
