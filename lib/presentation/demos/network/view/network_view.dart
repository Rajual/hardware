import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/network_service.dart';
import '../../../widgets/demo_scaffold.dart';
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

/// Vista de la demo de red (Req. 8.1–8.4).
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
        builder: (context, state) => DemoScaffold(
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
    final none = info?.kinds.contains(NetworkKind.none) ?? false;
    final ssid = info?.ssid;
    final ip = info?.ipAddress;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.loading && info == null) const Text(NetworkStrings.loading),
        if (info != null) ...[
          _Row(
            label: NetworkStrings.connection,
            value: NetworkStrings.kinds(info.kinds),
          ),
          _Row(
            label: NetworkStrings.ssid,
            value: ssid ?? NetworkStrings.unavailable,
          ),
          if (ssid == null && !none)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(NetworkStrings.cause(info.ssidCause)),
            ),
          _Row(
            label: NetworkStrings.ip,
            value: ip ?? NetworkStrings.unavailable,
          ),
        ],
        if (state.failure != null) ...[
          const SizedBox(height: 12),
          Semantics(liveRegion: true, child: Text(state.failure!.message)),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            onPressed: () =>
                context.read<NetworkBloc>().add(const NetworkRetryRequested()),
            child: const Text(NetworkStrings.retry),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text('$label: $value'),
      ),
    );
  }
}
