import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';

import 'bloc/permissions_debug_cubit.dart';

/// Textos en español de la pantalla de depuración.
abstract final class PermissionsDebugStrings {
  static const String title = 'Permisos y datos de la demo';
  static const String deleteButton = 'Borrar datos de la demo';
  static const String confirmTitle = '¿Borrar datos de la demo?';
  static const String confirmBody =
      'Se eliminarán los archivos temporales y los datos de todas las demos.';
  static const String cancel = 'Cancelar';
  static const String confirm = 'Borrar';
  static const String retry = 'Reintentar';
  static const String complete = 'Datos borrados correctamente.';
  static const String incomplete =
      'Borrado incompleto: no se pudieron eliminar algunos datos.';
  static const String running = 'Borrando datos…';

  static String permission(AppPermission p) => switch (p) {
    AppPermission.camera => 'Cámara',
    AppPermission.microphone => 'Micrófono',
    AppPermission.locationWhenInUse => 'Ubicación (en uso)',
    AppPermission.bluetoothScan => 'Bluetooth (escaneo)',
    AppPermission.bluetoothConnect => 'Bluetooth (conexión)',
    AppPermission.nfc => 'NFC',
    AppPermission.biometrics => 'Biometría',
    AppPermission.storage => 'Almacenamiento',
    AppPermission.notifications => 'Notificaciones',
  };

  static String state(PermissionState s) => switch (s) {
    PermissionState.granted => 'Concedido',
    PermissionState.denied => 'Denegado',
    PermissionState.permanentlyDenied => 'Denegado permanentemente',
    PermissionState.restricted => 'Restringido',
    PermissionState.limited => 'Limitado',
    PermissionState.notRequired => 'No requerido',
  };
}

class PermissionsDebugPage extends StatelessWidget {
  const PermissionsDebugPage({
    required this.gateway,
    required this.deleters,
    super.key,
  });

  final PermissionGateway gateway;
  final List<DemoDataDeleter> deleters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PermissionsDebugCubit(gateway: gateway, deleters: deleters)
            ..loadPermissions(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _confirmAndDelete(BuildContext context) async {
    final cubit = context.read<PermissionsDebugCubit>();
    final ok = await showDsConfirmDialog(
      context,
      title: PermissionsDebugStrings.confirmTitle,
      body: PermissionsDebugStrings.confirmBody,
      confirmLabel: PermissionsDebugStrings.confirm,
      cancelLabel: PermissionsDebugStrings.cancel,
      destructive: true,
    );
    if (ok) await cubit.deleteDemoData();
  }

  IconData _iconFor(AppPermission p) => switch (p) {
    AppPermission.camera => Icons.camera_alt_outlined,
    AppPermission.microphone => Icons.mic_none_outlined,
    AppPermission.locationWhenInUse => Icons.location_on_outlined,
    AppPermission.bluetoothScan => Icons.bluetooth_searching_outlined,
    AppPermission.bluetoothConnect => Icons.bluetooth_connected_outlined,
    AppPermission.nfc => Icons.nfc_outlined,
    AppPermission.biometrics => Icons.fingerprint_outlined,
    AppPermission.storage => Icons.folder_outlined,
    AppPermission.notifications => Icons.notifications_outlined,
  };

  DsTone _toneFor(PermissionState s) => switch (s) {
    PermissionState.granted => DsTone.success,
    PermissionState.denied || PermissionState.permanentlyDenied => DsTone.danger,
    PermissionState.restricted || PermissionState.limited => DsTone.warning,
    PermissionState.notRequired => DsTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: PermissionsDebugStrings.title,
      body: BlocBuilder<PermissionsDebugCubit, PermissionsDebugState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = [
            for (final e in state.permissions.entries)
              DsPermissionStatusEntry(
                icon: _iconFor(e.key),
                label: PermissionsDebugStrings.permission(e.key),
                statusLabel: PermissionsDebugStrings.state(e.value),
                tone: _toneFor(e.value),
              ),
          ];

          return ListView(
            padding: DsSpacing.pagePadding,
            children: [
              DsSectionCard(
                margin: const EdgeInsets.only(bottom: DsSpacing.lg),
                eyebrow: 'Diagnóstico del dispositivo',
                eyebrowIcon: Icons.memory_outlined,
                child: Text(
                  'Estado de integración de sensores y canales de plataforma.',
                  style: DsTypography.bodyMuted(context),
                ),
              ),
              DsPermissionStatusList(
                margin: const EdgeInsets.only(bottom: DsSpacing.lg),
                entries: entries,
              ),
              DsSectionCard(
                margin: const EdgeInsets.only(bottom: DsSpacing.lg),
                title: 'Almacenamiento Local de la Demo',
                footer: DsActionButton(
                  label: PermissionsDebugStrings.deleteButton,
                  icon: Icons.delete_outline,
                  variant: DsButtonVariant.destructive,
                  expand: true,
                  loading: state.phase == DeletionPhase.running,
                  onPressed: () => _confirmAndDelete(context),
                ),
                child: Text(
                  'Los datos y configuraciones se almacenan de forma local en '
                  'el dispositivo. Puedes restablecerlos en cualquier momento.',
                  style: DsTypography.bodyMuted(context),
                ),
              ),
              _DeletionStatus(state: state),
            ],
          );
        },
      ),
    );
  }
}

class _DeletionStatus extends StatelessWidget {
  const _DeletionStatus({required this.state});

  final PermissionsDebugState state;

  @override
  Widget build(BuildContext context) {
    switch (state.phase) {
      case DeletionPhase.idle:
        return const SizedBox.shrink();
      case DeletionPhase.running:
        return const DsBanner(
          message: PermissionsDebugStrings.running,
          tone: DsTone.info,
        );
      case DeletionPhase.complete:
        return const DsBanner(
          message: PermissionsDebugStrings.complete,
          tone: DsTone.success,
        );
      case DeletionPhase.incomplete:
        return DsBanner(
          message: PermissionsDebugStrings.incomplete,
          tone: DsTone.danger,
          actions: [
            DsActionButton(
              label: PermissionsDebugStrings.retry,
              icon: Icons.refresh,
              variant: DsButtonVariant.secondary,
              onPressed: () =>
                  context.read<PermissionsDebugCubit>().retryDeletion(),
            ),
          ],
        );
    }
  }
}
