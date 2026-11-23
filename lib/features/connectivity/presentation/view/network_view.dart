import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../../domain/network_service.dart';
import '../bloc/network_bloc.dart';

/// Textos en español de la demo de red.
abstract final class NetworkStrings {
  static const String title = 'Red';
  static const String connection = 'Tipo de conexión';
  static const String ssid = 'SSID';
  static const String ip = 'Dirección IP';
  static const String unavailable = 'No disponible';
  static const String retry = 'Reintentar';
  static const String loading = 'Consultando red…';
  static const String causeLocation =
      'Falta el permiso de ubicación, necesario para leer el SSID.';
  static const String causePlatform =
      'La plataforma restringe el acceso al SSID.';

  static String kind(NetworkKind k) => switch (k) {
    NetworkKind.wifi => 'Wi-Fi',
    NetworkKind.mobile => 'Móvil',
    NetworkKind.ethernet => 'Ethernet',
    NetworkKind.bluetooth => 'Bluetooth',
    NetworkKind.vpn => 'VPN',
    NetworkKind.other => 'Otra',
    NetworkKind.none => 'Ninguna',
  };

  static String kinds(Set<NetworkKind> kinds) => kinds.map(kind).join(', ');

  static String cause(SsidUnavailableCause? c) => switch (c) {
    SsidUnavailableCause.locationPermission => causeLocation,
    _ => causePlatform,
  };
}

/// Vista de la demo de red (Req. 8.1–8.4, Stitch Feature 08).
class NetworkView extends StatelessWidget {
  const NetworkView({
    required this.createBloc,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final NetworkBloc Function() createBloc;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NetworkBloc>(
      create: (_) => createBloc()..add(const NetworkStarted()),
      child: BlocBuilder<NetworkBloc, NetworkState>(
        builder: (context, state) => DsActionDemoTemplate(
          title: NetworkStrings.title,
          subscriptionActive: state.subscriptionActive,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: _NetworkBody(state: state),
        ),
      ),
    );
  }
}

class _NetworkBody extends StatefulWidget {
  const _NetworkBody({required this.state});

  final NetworkState state;

  @override
  State<_NetworkBody> createState() => _NetworkBodyState();
}

class _NetworkBodyState extends State<_NetworkBody> {
  bool _manualProbeDone = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final info = state.info;
    final none = info?.kinds.contains(NetworkKind.none) ?? true;
    final ssid = info?.ssid;
    final ip = info?.ipAddress;

    return ListView(
      padding: DsSpacing.pagePadding,
      children: [
        if (state.loading && info == null)
          const DsEmptyState(
            message: NetworkStrings.loading,
            icon: Icons.wifi_find,
          ),
        if (info != null) ...[
          DsTelemetryPanel(
            title: 'Estado de red actual',
            trailing: DsBadge(
              label: none ? 'Sin enlace' : 'Enlace Activo',
              tone: none ? DsTone.danger : DsTone.success,
              showDot: true,
            ),
            children: [
              DsKeyValueRow(
                icon: Icons.wifi,
                label: NetworkStrings.connection,
                value: NetworkStrings.kinds(info.kinds),
              ),
              DsKeyValueRow(
                icon: Icons.router_outlined,
                label: NetworkStrings.ssid,
                value: ssid ?? NetworkStrings.unavailable,
              ),
              if (ssid == null && !none)
                DsBanner(
                  message: NetworkStrings.cause(info.ssidCause),
                  tone: DsTone.warning,
                ),
              DsKeyValueRow(
                icon: Icons.lan_outlined,
                label: NetworkStrings.ip,
                value: ip ?? NetworkStrings.unavailable,
              ),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
          DsMissionChecklistCard(
            title: 'Reto de Diagnóstico de Enlace',
            missions: [
              DsMissionItem(
                title: '1. Verificar transporte de red activo',
                subtitle: 'Detecta una interfaz Wi-Fi, móvil o Ethernet.',
                done: !none,
              ),
              DsMissionItem(
                title: '2. Resolver dirección IP local',
                subtitle: 'Confirma la asignación de dirección IPv4/IPv6.',
                done: ip != null && ip.isNotEmpty,
              ),
              DsMissionItem(
                title: '3. Revalidar enlace bajo demanda',
                subtitle: 'Pulsa "Reintentar" para ejecutar un sondeo activo.',
                done: _manualProbeDone,
              ),
            ],
          ),
        ],
        if (state.failure != null) ...[
          const SizedBox(height: DsSpacing.md),
          DsBanner(message: state.failure!.message, tone: DsTone.danger),
        ],
        const SizedBox(height: DsSpacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: DsActionButton(
            label: NetworkStrings.retry,
            icon: Icons.refresh,
            onPressed: () {
              setState(() => _manualProbeDone = true);
              context.read<NetworkBloc>().add(const NetworkRetryRequested());
            },
          ),
        ),
      ],
    );
  }
}
