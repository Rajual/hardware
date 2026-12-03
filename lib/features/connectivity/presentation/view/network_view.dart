import 'package:flutter/foundation.dart' show kIsWeb;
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
  static const String webProfile = 'Perfil de enlace (Web)';
  static const String unavailable = 'No disponible';
  static const String refresh = 'Actualizar';
  static const String retry = 'Reintentar';
  static const String loading = 'Consultando red…';
  static const String causeLocation =
      'Falta el permiso de ubicación, necesario para leer el SSID.';
  static const String causePlatform =
      'La plataforma restringe el acceso al SSID.';
  static const String causeWebPrivacy =
      'En Web el navegador oculta el SSID y la IP local por privacidad (anti-fingerprinting).';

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
    _ => kIsWeb ? causeWebPrivacy : causePlatform,
  };
}

/// Vista de la demo de red.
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

class _NetworkBody extends StatelessWidget {
  const _NetworkBody({required this.state});

  final NetworkState state;

  @override
  Widget build(BuildContext context) {
    final info = state.info;
    final none = info?.kinds.contains(NetworkKind.none) ?? true;
    final hasActiveLink = info != null && !none && state.failure == null;

    final telemetrySection = _buildTelemetrySection(context, info, none, hasActiveLink);
    final platformNotesCard = _PlatformCapabilitiesCard();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: telemetrySection),
                const SizedBox(width: DsSpacing.lg),
                Expanded(flex: 2, child: platformNotesCard),
              ],
            ),
          );
        }

        return ListView(
          padding: DsSpacing.pagePadding,
          children: [
            telemetrySection,
            const SizedBox(height: DsSpacing.md),
            platformNotesCard,
          ],
        );
      },
    );
  }

  Widget _buildTelemetrySection(
    BuildContext context,
    NetworkInfo? info,
    bool none,
    bool hasActiveLink,
  ) {
    final ssid = info?.ssid;
    final ip = info?.ipAddress;
    final webProfile = _formatWebMetrics(info);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              if (webProfile != null)
                DsKeyValueRow(
                  icon: Icons.speed,
                  label: NetworkStrings.webProfile,
                  value: webProfile,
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
        ],
        if (state.failure != null) ...[
          DsBanner(message: state.failure!.message, tone: DsTone.danger),
          const SizedBox(height: DsSpacing.md),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: DsActionButton(
            label: hasActiveLink
                ? NetworkStrings.refresh
                : NetworkStrings.retry,
            icon: Icons.refresh,
            onPressed: () =>
                context.read<NetworkBloc>().add(const NetworkRetryRequested()),
          ),
        ),
      ],
    );
  }

  String? _formatWebMetrics(NetworkInfo? info) {
    if (info == null) return null;
    final parts = <String>[
      if (info.effectiveType != null) info.effectiveType!.toUpperCase(),
      if (info.downlinkMbps != null)
        '${info.downlinkMbps!.toStringAsFixed(1)} Mbps',
      if (info.rttMs != null) 'RTT ${info.rttMs} ms',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

class _PlatformCapabilitiesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const DsTelemetryPanel(
      title: 'Capacidades por plataforma',
      children: [
        DsKeyValueRow(
          icon: Icons.android,
          label: 'Android / iOS',
          value: 'Tipo de enlace, SSID e IP local (con permiso de ubicación).',
        ),
        DsKeyValueRow(
          icon: Icons.language,
          label: 'Web (Navegador)',
          value:
              'Estado online y Network Information API; SSID e IP bloqueados por sandbox.',
        ),
        DsKeyValueRow(
          icon: Icons.desktop_windows_outlined,
          label: 'Linux / macOS / Windows',
          value: 'Detección de interfaz activa sin permisos adicionales.',
        ),
      ],
    );
  }
}
