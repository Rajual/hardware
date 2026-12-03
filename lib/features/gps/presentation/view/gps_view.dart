import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';

import '../../domain/gps_service.dart';
import '../bloc/gps_bloc.dart';

/// Textos en español de la demo de GPS.
abstract final class GpsStrings {
  static const String title = 'GPS';
  static const String permissionReason =
      'La demo de GPS necesita acceder a tu ubicación mientras la app está en '
      'uso para mostrar la posición del dispositivo.';
  static const String serviceLabel = 'Servicio de ubicación';
  static const String serviceEnabled = 'habilitado';
  static const String serviceDisabled = 'deshabilitado';
  static const String serviceUnsupported = 'no soportado';
  static const String serviceUnknown = 'comprobando…';
  static const String openLocationSettings = 'Abrir ajustes de ubicación';
  static const String accuracyLabel = 'Precisión';
  static const String accuracyLow = 'Baja';
  static const String accuracyMedium = 'Media';
  static const String accuracyHigh = 'Alta';
  static const String getPosition = 'Obtener posición';
  static const String tracking = 'Rastreo en tiempo real';
  static const String noPosition = 'Aún no hay posición.';
  static const String approximate = 'Ubicación aproximada (por IP)';
  static const String showCoordinates = 'Mostrar coordenadas';
  static const String hideCoordinates = 'Ocultar coordenadas';
  static const String hiddenCoordinates =
      'Coordenadas ocultas para proteger tus datos sensibles.';
  static const String consentTitle = 'Ubicación aproximada por IP';
  static const String consentBody =
      'No se puede usar el GPS. ¿Permites una única consulta de red por HTTPS '
      'para estimar tu ubicación a partir de tu dirección IP?';
  static const String consentAccept = 'Permitir';
  static const String consentReject = 'Rechazar';

  static String serviceName(LocationServiceStatus? s) => switch (s) {
    LocationServiceStatus.enabled => serviceEnabled,
    LocationServiceStatus.disabled => serviceDisabled,
    LocationServiceStatus.unsupported => serviceUnsupported,
    null => serviceUnknown,
  };

  static String accuracyName(AccuracyLevel a) => switch (a) {
    AccuracyLevel.low => accuracyLow,
    AccuracyLevel.medium => accuracyMedium,
    AccuracyLevel.high => accuracyHigh,
  };
}

/// Vista simple de la demo de GPS.
class GpsView extends StatelessWidget {
  const GpsView({
    required this.createBloc,
    required this.permissionGateway,
    required this.onOpenLocationSettings,
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final GpsBloc Function() createBloc;
  final PermissionGateway permissionGateway;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final LifecycleCoordinator? coordinator;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GpsBloc>(
      create: (_) => createBloc()..add(const GpsStarted()),
      child: _GpsScaffold(
        permissionGateway: permissionGateway,
        onOpenLocationSettings: onOpenLocationSettings,
        onOpenTheory: onOpenTheory,
        onBack: onBack,
        coordinator: coordinator,
      ),
    );
  }
}

class _GpsScaffold extends StatelessWidget {
  const _GpsScaffold({
    required this.permissionGateway,
    required this.onOpenLocationSettings,
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
  });

  final PermissionGateway permissionGateway;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final LifecycleCoordinator? coordinator;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GpsBloc>();
    return DemoScaffold(
      title: GpsStrings.title,
      onOpenTheory: onOpenTheory,
      onBack: onBack,
      subscriptionActive: context.select<GpsBloc, bool>((b) => b.state.tracking),
      lifecycle: DemoLifecycleBinding.forBloc(
        coordinator: coordinator,
        name: GpsStrings.title,
        bloc: bloc,
        isActive: (s) => s.tracking,
        pause: () => bloc.add(const GpsTrackingToggled(enabled: false)),
        resume: () {},
        errorOf: (s) => s.failure,
      ),
      body: PermissionFlowGate(
        gateway: permissionGateway,
        permission: AppPermission.locationWhenInUse,
        reason: GpsStrings.permissionReason,
        onReturnToMenu: onBack,
        builder: (context, _) => _GpsBody(
          onOpenLocationSettings: onOpenLocationSettings,
        ),
      ),
    );
  }
}

class _GpsBody extends StatefulWidget {
  const _GpsBody({required this.onOpenLocationSettings});

  final VoidCallback onOpenLocationSettings;

  @override
  State<_GpsBody> createState() => _GpsBodyState();
}

class _GpsBodyState extends State<_GpsBody> {
  bool _consentOpen = false;

  Future<void> _showIpConsent(BuildContext context) async {
    if (_consentOpen) return;
    _consentOpen = true;
    final bloc = context.read<GpsBloc>();
    final accepted = await showDsConfirmDialog(
      context,
      title: GpsStrings.consentTitle,
      body: GpsStrings.consentBody,
      confirmLabel: GpsStrings.consentAccept,
      cancelLabel: GpsStrings.consentReject,
    );
    _consentOpen = false;
    if (!mounted) return;
    bloc.add(GpsIpConsentAnswered(consented: accepted));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GpsBloc, GpsState>(
      listenWhen: (a, b) => !a.ipConsentRequired && b.ipConsentRequired,
      listener: (context, state) {
        if (state.ipConsentRequired) {
          _showIpConsent(context);
        }
      },
      builder: (context, state) {
        final bloc = context.read<GpsBloc>();
        final pos = state.position;
        final disabled = state.serviceStatus == LocationServiceStatus.disabled;

        return ListView(
          padding: DsSpacing.pagePadding,
          children: [
            if (state.failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: DsSpacing.md),
                child: SensorErrorBanner(
                  message: state.failure!.message,
                  onRetry: () => bloc.add(const GpsPositionRequested()),
                ),
              ),
            DsSectionCard(
              eyebrow: 'RECEPTOR GNSS',
              title: 'Estado y precisión',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DsMetricTile(
                    label: GpsStrings.serviceLabel,
                    value: GpsStrings.serviceName(state.serviceStatus),
                  ),
                  if (disabled) ...[
                    const SizedBox(height: DsSpacing.sm),
                    DsActionButton(
                      label: GpsStrings.openLocationSettings,
                      icon: Icons.settings,
                      variant: DsButtonVariant.secondary,
                      onPressed: widget.onOpenLocationSettings,
                    ),
                  ],
                  const SizedBox(height: DsSpacing.md),
                  SegmentedButton<AccuracyLevel>(
                    segments: [
                      for (final level in AccuracyLevel.values)
                        ButtonSegment<AccuracyLevel>(
                          value: level,
                          label: Text(GpsStrings.accuracyName(level)),
                        ),
                    ],
                    selected: {state.accuracy},
                    onSelectionChanged: (s) =>
                        bloc.add(GpsAccuracyChanged(s.first)),
                  ),
                  const SizedBox(height: DsSpacing.md),
                  DsActionButton(
                    label: GpsStrings.getPosition,
                    icon: Icons.my_location,
                    onPressed: state.loading
                        ? null
                        : () => bloc.add(const GpsPositionRequested()),
                  ),
                  const SizedBox(height: DsSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(GpsStrings.tracking),
                    value: state.tracking,
                    onChanged: (v) => bloc.add(GpsTrackingToggled(enabled: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DsSpacing.md),
            DsSectionCard(
              eyebrow: state.isApproximate
                  ? GpsStrings.approximate
                  : 'POSICIÓN ACTUAL',
              title: 'Coordenadas',
              footer: pos != null
                  ? DsActionButton(
                      label: state.coordinatesVisible
                          ? GpsStrings.hideCoordinates
                          : GpsStrings.showCoordinates,
                      icon: state.coordinatesVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                      variant: DsButtonVariant.secondary,
                      onPressed: () =>
                          bloc.add(const GpsCoordinatesRevealToggled()),
                    )
                  : null,
              child: pos == null
                  ? const Text(GpsStrings.noPosition)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.coordinatesVisible) ...[
                          DsMetricTile(
                            label: 'Latitud / Longitud',
                            value:
                                '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}',
                          ),
                        ] else
                          const Text(GpsStrings.hiddenCoordinates),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
