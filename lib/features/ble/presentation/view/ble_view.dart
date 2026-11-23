import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';

import '../../domain/ble_service.dart';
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

/// Vista de la demo BLE (Req. 8.5–8.10, 8.16, Stitch Feature 09).
class BleView extends StatelessWidget {
  const BleView({
    required this.createBloc,
    required this.permissionGateway,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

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
        final hasStrongBeacon = state.devices.any((d) => d.rssi >= -75);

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
            DsSectionCard(
              eyebrow: 'ESPECTRO 2.4 GHZ • GATT',
              title: 'Escáner de balizas Bluetooth LE',
              trailing: DsBadge(
                label: '${state.devices.length} nodos',
                tone: state.devices.isNotEmpty ? DsTone.info : DsTone.neutral,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: DsSpacing.minButtonSize,
                          shape: RoundedRectangleBorder(
                            borderRadius: DsRadius.lgAll,
                          ),
                        ),
                        onPressed: state.scanning || blocked
                            ? null
                            : () => bloc.add(const BleScanStarted()),
                        child: const Text(BleStrings.startScan),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: DsSpacing.minButtonSize,
                          shape: RoundedRectangleBorder(
                            borderRadius: DsRadius.lgAll,
                          ),
                        ),
                        onPressed: state.scanning
                            ? () => bloc.add(const BleScanStopped())
                            : null,
                        child: const Text(BleStrings.stopScan),
                      ),
                    ],
                  ),
                  if (state.scanning)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(BleStrings.scanning),
                    ),
                  if (state.connection != null)
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'Conexión: ${BleStrings.status(state.connection!)}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (state.failure != null) ...[
              const SizedBox(height: 8),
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
            ],
            const SizedBox(height: 12),
            if (state.devices.isEmpty)
              const DsEmptyState(
                icon: Icons.bluetooth_searching,
                message: BleStrings.noDevices,
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < state.devices.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        minVerticalPadding: 12,
                        leading: DsIconBox(
                          icon: Icons.bluetooth,
                          tone: state.devices[i].rssi >= -70
                              ? DsTone.success
                              : DsTone.info,
                          size: 40,
                          iconSize: 20,
                        ),
                        title: Text(
                          state.devices[i].name.isEmpty
                              ? BleStrings.unnamed
                              : state.devices[i].name,
                        ),
                        subtitle: Text(
                          '${state.devices[i].id}\n${state.devices[i].rssi} dBm',
                        ),
                        isThreeLine: true,
                        selected: state.devices[i].id == state.selectedId,
                        onTap: () =>
                            bloc.add(BleDeviceSelected(state.devices[i].id)),
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 16),
            DsMissionChecklistCard(
              title: 'Reto Cazador de Balizas BLE',
              missions: [
                DsMissionItem(
                  title: '1. Detectar periféricos en 2.4 GHz',
                  subtitle: 'Inicia el escaneo y descubre al menos un nodo BLE.',
                  done: state.devices.isNotEmpty,
                ),
                DsMissionItem(
                  title: '2. Localizar baliza cercana (≥ -75 dBm)',
                  subtitle: 'Acércate a un dispositivo para obtener señal fuerte.',
                  done: hasStrongBeacon,
                ),
                DsMissionItem(
                  title: '3. Seleccionar e interrogar nodo GATT',
                  subtitle: 'Toca un dispositivo de la lista para iniciar conexión.',
                  done: state.selectedId != null,
                ),
              ],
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
    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.sm),
      child: DsBanner(
        message: text,
        tone: DsTone.warning,
        actions: actions,
      ),
    );
  }
}
