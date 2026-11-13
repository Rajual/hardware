import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/permission_state.dart';
import '../../domain/services/permission_gateway.dart';
import '../widgets/demo_scaffold.dart';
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(PermissionsDebugStrings.confirmTitle),
        content: const Text(PermissionsDebugStrings.confirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(PermissionsDebugStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(PermissionsDebugStrings.confirm),
          ),
        ],
      ),
    );
    if (ok ?? false) await cubit.deleteDemoData();
  }

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: PermissionsDebugStrings.title,
      body: BlocBuilder<PermissionsDebugCubit, PermissionsDebugState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final e in state.permissions.entries)
                ListTile(
                  title: Text(PermissionsDebugStrings.permission(e.key)),
                  trailing: Text(PermissionsDebugStrings.state(e.value)),
                ),
              const Divider(),
              FilledButton.icon(
                onPressed: state.phase == DeletionPhase.running
                    ? null
                    : () => _confirmAndDelete(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text(PermissionsDebugStrings.deleteButton),
              ),
              const SizedBox(height: 12),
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
        return Semantics(
          liveRegion: true,
          child: const Text(PermissionsDebugStrings.running),
        );
      case DeletionPhase.complete:
        return Semantics(
          liveRegion: true,
          child: const Text(PermissionsDebugStrings.complete),
        );
      case DeletionPhase.incomplete:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                PermissionsDebugStrings.incomplete,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<PermissionsDebugCubit>().retryDeletion(),
              icon: const Icon(Icons.refresh),
              label: const Text(PermissionsDebugStrings.retry),
            ),
          ],
        );
    }
  }
}
