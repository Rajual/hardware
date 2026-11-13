import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/ble_service.dart';
import '../../../../domain/services/permission_gateway.dart';
import '../../../permissions/permission_flow_gate.dart';
import '../../../widgets/demo_scaffold.dart';
import '../bloc/ble_bloc.dart';

/// Textos en español de la demo BLE.
abstract final class BleStrings {
  static const String title = 'Bluetooth LE';
  static const String scanReason =
      'La demo BLE necesita buscar dispositivos Bluetooth cercanos.';
  static const String connectReason =
      'La demo BLE necesita conectarse al dispositivo que selecciones.';
  static const String startScan = 'Iniciar escaneo';
  static const String stopScan = 'Detener escaneo';
  static const String scanning = 'Escaneando (máximo 10 s)…';
  static const String noDevices = 'Aún no hay dispositivos detectados.';
  static const String unnamed = 'Sin nombre';
  static const String btOff =
      'El Bluetooth está apagado. Actívalo para escanear dispositivos.';
  static const String btUnauthorized =
      'La app no tiene autorización para usar el Bluetooth.';
  static const String btUnsupported =
      'Este dispositivo no soporta Bluetooth LE.';
  static const String enable = 'Activar Bluetooth';
  static const String openSettings = 'Abrir ajustes';
  static const String retry = 'Reintentar';

  static String status(BleConnectionStatus s) => switch (s) {
    BleConnectionStatus.connecting => 'Conectando…',
    BleConnectionStatus.connected => 'Conectado',
    BleConnectionStatus.disconnected => 'Desconectado',
    BleConnectionStatus.failed => 'Fallido',
  };

  static String adapterMessage(BleAdapterState s) => switch (s) {
    BleAdapterState.off => btOff,
    BleAdapterState.unauthorized => btUnauthorized,
    BleAdapterState.unsupported => btUnsupported,
    BleAdapterState.on => '',
  };
}

/// Vista de la demo BLE (Req. 8.5–8.10, 8.16).
class BleView extends StatelessWidget {
  const BleView({
    required this.createBloc,
    required this.permissionGateway,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  /// `BlocProvider` cierra el bloc al salir, lo que detiene el escaneo y
  /// desconecta en < 500 ms (Req. 8.16).
  final BleBloc Function() createBloc;
  final PermissionGateway permissionGateway;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BleBloc>(
      create: (_) => createBloc(),
      child: BlocBuilder<BleBloc, BleState>(
        buildWhen: (a, b) => a.scanning != b.scanning,
        builder: (context, state) => DemoScaffold(
          title: BleStrings.title,
          subscriptionActive: state.scanning,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: PermissionFlowGate(
            gateway: permissionGateway,
            permission: AppPermission.bluetoothScan,
            reason: BleStrings.scanReason,
            onReturnToMenu: onBack,
            builder: (context, _) => PermissionFlowGate(
              gateway: permissionGateway,
              permission: AppPermission.bluetoothConnect,
              reason: BleStrings.connectReason,
              onReturnToMenu: onBack,
              builder: (context, _) =>
                  _BleContent(permissionGateway: permissionGateway),
            ),
          ),
        ),
      ),
    );
  }
}

class _BleContent extends StatefulWidget {
  const _BleContent({required this.permissionGateway});

  final PermissionGateway permissionGateway;

  @override
  State<_BleContent> createState() => _BleContentState();
}

class _BleContentState extends State<_BleContent> {
  @override
  void initState() {
    super.initState();
    context.read<BleBloc>().add(const BleStarted());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BleBloc, BleState>(
      builder: (context, state) {
        final bloc = context.read<BleBloc>();
        final adapter = state.adapter;
        final blocked = adapter != null && adapter != BleAdapterState.on;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (blocked)
              _Notice(
                text: BleStrings.adapterMessage(adapter),
                actions: [
                  if (adapter == BleAdapterState.off)
                    TextButton(
                      onPressed: () => bloc.add(const BleEnableRequested()),
                      child: const Text(BleStrings.enable),
                    ),
                  if (adapter != BleAdapterState.unsupported ||
                      state.enableUnsupported)
                    TextButton(
                      onPressed: widget.permissionGateway.openSettings,
                      child: const Text(BleStrings.openSettings),
                    ),
                ],
              ),
            if (state.enableUnsupported && !blocked)
              _Notice(
                text: BleStrings.btOff,
                actions: [
                  TextButton(
                    onPressed: widget.permissionGateway.openSettings,
                    child: const Text(BleStrings.openSettings),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton(
                  onPressed: state.scanning || blocked
                      ? null
                      : () => bloc.add(const BleScanStarted()),
                  child: const Text(BleStrings.startScan),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: state.scanning
                      ? () => bloc.add(const BleScanStopped())
                      : null,
                  child: const Text(BleStrings.stopScan),
                ),
              ],
            ),
            if (state.scanning)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(BleStrings.scanning),
              ),
            if (state.connection != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Conexión: ${BleStrings.status(state.connection!)}',
                  ),
                ),
              ),
            if (state.failure != null)
              _Notice(
                text: state.failure!.message,
                actions: [
                  if (state.selectedId != null &&
                      state.connection == BleConnectionStatus.failed)
                    TextButton(
                      onPressed: () =>
                          bloc.add(BleDeviceSelected(state.selectedId!)),
                      child: const Text(BleStrings.retry),
                    ),
                ],
              ),
            const SizedBox(height: 8),
            if (state.devices.isEmpty)
              const Text(BleStrings.noDevices)
            else
              for (final d in state.devices)
                ListTile(
                  minVerticalPadding: 12,
                  title: Text(d.name.isEmpty ? BleStrings.unnamed : d.name),
                  subtitle: Text('${d.id}\n${d.rssi} dBm'),
                  isThreeLine: true,
                  selected: d.id == state.selectedId,
                  onTap: () => bloc.add(BleDeviceSelected(d.id)),
                ),
          ],
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.actions});

  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: scheme.onSecondaryContainer)),
            if (actions.isNotEmpty) Wrap(spacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}
