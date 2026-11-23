import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/learning/challenge.dart';
import 'package:hardware/core/learning/challenge_catalog.dart';
import 'package:hardware/core/learning/challenge_cubit.dart';
import 'package:hardware/core/learning/distance_rules.dart';
import 'package:hardware/core/learning/failure_rules.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';
import 'package:hardware/features/gps/presentation/bloc/trail_cubit.dart';
import 'package:hardware/features/gps/presentation/widgets/trail_view.dart';

import '../../domain/geo_position.dart';
import '../../domain/gps_service.dart';
import '../bloc/gps_bloc.dart';

/// Textos en español de la demo de GPS.
abstract final class GpsStrings {
  static const String title = 'GPS';
  static const String permissionReason =
      'La demo de GPS necesita acceder a tu ubicación mientras la app está en '
      'uso para mostrar la posición del dispositivo.';
  static const String serviceLabel = 'Servicio de ubicación';
  static const String permissionLabel = 'Permiso de ubicación';
  static const String serviceEnabled = 'habilitado';
  static const String serviceDisabled = 'deshabilitado';
  static const String serviceUnsupported = 'no soportado';
  static const String serviceUnknown = 'comprobando…';
  static const String disabledWarning =
      'El servicio de ubicación del dispositivo está deshabilitado.';
  static const String openLocationSettings = 'Abrir ajustes de ubicación';
  static const String accuracyLabel = 'Precisión';
  static const String currentAccuracyLabel = 'Precisión actual';
  static const String accuracyLow = 'Baja';
  static const String accuracyMedium = 'Media';
  static const String accuracyHigh = 'Alta';
  static const String getPosition = 'Obtener posición';
  static const String loading = 'Obteniendo posición…';
  static const String tracking = 'Rastreo en tiempo real';
  static const String distanceFilter = 'Filtro de distancia';
  static const String distanceFilterInfo = 'Filtro';
  static const String distanceLabel = 'Distancia';
  static const String retry = 'Reintentar';
  static const String noPosition = 'Aún no hay posición.';
  static const String approximate = 'Ubicación aproximada (por IP)';
  static const String showCoordinates = 'Mostrar coordenadas';
  static const String hideCoordinates = 'Ocultar coordenadas';
  static const String hiddenCoordinates =
      'Coordenadas ocultas para proteger tus datos sensibles.';
  static const String consentTitle = 'Ubicación aproximada por IP';
  static const String consentBody =
      'No se puede usar el GPS. ¿Permites una única consulta de red por HTTPS '
      'para estimar tu ubicación a partir de tu dirección IP? Si rechazas, no '
      'se hará ninguna petición de red y se mostrará el error correspondiente.';
  static const String consentAccept = 'Permitir';
  static const String consentReject = 'Rechazar';

  static String permissionName(PermissionState s) => switch (s) {
    PermissionState.granted => 'concedido',
    PermissionState.denied => 'denegado',
    PermissionState.permanentlyDenied => 'denegado permanentemente',
    PermissionState.restricted => 'restringido',
    PermissionState.limited => 'limitado',
    PermissionState.notRequired => 'no requerido',
  };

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

/// Vista de la demo de GPS (Stitch Feature 07: Receptor Satelital GNSS).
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

  final LifecycleCoordinator? coordinator;

  DemoLifecycleBinding _lifecycle(GpsBloc bloc) => DemoLifecycleBinding.forBloc(
    coordinator: coordinator,
    name: GpsStrings.title,
    bloc: bloc,
    isActive: (s) => s.tracking,
    pause: () => bloc.add(const GpsTrackingToggled(enabled: false)),
    resume: () => bloc.add(const GpsTrackingToggled(enabled: true)),
    errorOf: (s) => s.failure,
  );

  final GpsBloc Function() createBloc;
  final PermissionGateway permissionGateway;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GpsBloc>(
      create: (_) => createBloc(),
      child: BlocBuilder<GpsBloc, GpsState>(
        buildWhen: (a, b) => a.tracking != b.tracking,
        builder: (context, state) => DemoScaffold(
          title: GpsStrings.title,
          subscriptionActive: state.tracking,
          lifecycle: _lifecycle(context.read<GpsBloc>()),
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: PermissionFlowGate(
            gateway: permissionGateway,
            permission: AppPermission.locationWhenInUse,
            reason: GpsStrings.permissionReason,
            onReturnToMenu: onBack,
            builder: (context, permission) => _GpsContent(
              permission: permission,
              onOpenLocationSettings: onOpenLocationSettings,
            ),
          ),
        ),
      ),
    );
  }
}

class _GpsContent extends StatefulWidget {
  const _GpsContent({
    required this.permission,
    required this.onOpenLocationSettings,
  });

  final PermissionState permission;
  final VoidCallback onOpenLocationSettings;

  @override
  State<_GpsContent> createState() => _GpsContentState();
}

class _GpsContentState extends State<_GpsContent> {
  bool _dialogOpen = false;
  late final ChallengeCubit<FixObservation> _challengeCubit;
  late final TrailCubit _trailCubit;
  final DistanceAccumulator _distanceAccumulator = DistanceAccumulator();
  bool _challengeStarted = false;

  @override
  void initState() {
    super.initState();
    _challengeCubit = ChallengeCubit<FixObservation>(buildGpsChallenge());
    _trailCubit = TrailCubit();
    context.read<GpsBloc>().add(const GpsStarted());
    context.read<GpsBloc>().add(const GpsDistanceFilterChanged(5));
  }

  @override
  void dispose() {
    _challengeCubit.close();
    _trailCubit.close();
    super.dispose();
  }

  void _onPosition(GeoPosition p) {
    final obs = _distanceAccumulator.add(
      latitude: p.latitude,
      longitude: p.longitude,
      accuracyMeters: p.accuracy,
    );
    if (_challengeStarted) {
      _challengeCubit.observe(obs, DateTime.now());
    }
    if (_trailCubit.state.enabled) {
      _trailCubit.addFix(
        latitude: p.latitude,
        longitude: p.longitude,
        accuracy: p.accuracy,
      );
    }
  }

  Future<void> _askConsent() async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    final bloc = context.read<GpsBloc>();
    final consented = await showDsConfirmDialog(
      context,
      title: GpsStrings.consentTitle,
      body: GpsStrings.consentBody,
      confirmLabel: GpsStrings.consentAccept,
      cancelLabel: GpsStrings.consentReject,
      barrierDismissible: false,
    );
    _dialogOpen = false;
    if (bloc.isClosed) return;
    bloc.add(GpsIpConsentAnswered(consented: consented));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GpsBloc, GpsState>(
      listenWhen: (a, b) =>
          (!a.ipConsentRequired && b.ipConsentRequired) ||
          a.position != b.position,
      listener: (context, state) {
        if (state.ipConsentRequired) {
          _askConsent();
        }
        if (state.position != null) {
          _onPosition(state.position!);
        }
      },
      builder: (context, state) {
        final bloc = context.read<GpsBloc>();
        final disabled = state.serviceStatus == LocationServiceStatus.disabled;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.failure != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FailureExplainer(
                    explanation: explainFailure(state.failure!),
                    technicalDetail: state.failure!.message,
                    onRetry: () => bloc.add(const GpsPositionRequested()),
                    onOpenSettings: widget.onOpenLocationSettings,
                  ),
                ),
              DsSectionCard(
                eyebrow: 'RECEPTOR SATELITAL • GNSS',
                title: 'Estado y configuración de rastreo',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatusRow(
                      label: GpsStrings.serviceLabel,
                      value: GpsStrings.serviceName(state.serviceStatus),
                    ),
                    _StatusRow(
                      label: GpsStrings.permissionLabel,
                      value: GpsStrings.permissionName(widget.permission),
                    ),
                    if (disabled) ...[
                      const SizedBox(height: 8),
                      DsBanner(
                        message: GpsStrings.disabledWarning,
                        tone: DsTone.warning,
                        actions: [
                          TextButton(
                            onPressed: widget.onOpenLocationSettings,
                            child: const Text(GpsStrings.openLocationSettings),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      GpsStrings.accuracyLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<AccuracyLevel>(
                        segments: [
                          for (final level in AccuracyLevel.values)
                            ButtonSegment(
                              value: level,
                              label: Text(GpsStrings.accuracyName(level)),
                            ),
                        ],
                        selected: {state.accuracy},
                        onSelectionChanged: (s) =>
                            bloc.add(GpsAccuracyChanged(s.first)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(GpsStrings.tracking),
                      value: state.tracking,
                      onChanged: disabled
                          ? null
                          : (v) => bloc.add(GpsTrackingToggled(enabled: v)),
                    ),
                    Semantics(
                      label:
                          '${GpsStrings.distanceFilter}: '
                          '${state.distanceFilterMeters} metros',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${GpsStrings.distanceFilterInfo}: ${state.distanceFilterMeters} m',
                          ),
                          Slider(
                            value: state.distanceFilterMeters.toDouble().clamp(
                              0,
                              1000,
                            ),
                            max: 1000,
                            divisions: 100,
                            label: '${state.distanceFilterMeters} m',
                            onChanged: (v) =>
                                bloc.add(GpsDistanceFilterChanged(v.round())),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: DsSpacing.minButtonSize,
                        shape: RoundedRectangleBorder(
                          borderRadius: DsRadius.lgAll,
                        ),
                      ),
                      onPressed: disabled || state.loading
                          ? null
                          : () => bloc.add(const GpsPositionRequested()),
                      child: Text(
                        state.loading
                            ? GpsStrings.loading
                            : GpsStrings.getPosition,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsSectionCard(
                eyebrow: 'TELEMETRÍA GEODÉSICA',
                title: 'Distancia y coordenadas',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label:
                          '${GpsStrings.distanceLabel}: ${_distanceAccumulator.totalMeters.toStringAsFixed(1)} m',
                      excludeSemantics: true,
                      child: Text(
                        '${GpsStrings.distanceLabel}: ${_distanceAccumulator.totalMeters.toStringAsFixed(1)} m',
                        key: const Key('gps_distance'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (state.position != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${GpsStrings.currentAccuracyLabel}: ${state.position!.accuracy.toStringAsFixed(1)} m',
                      ),
                    ],
                    const SizedBox(height: 12),
                    _PositionCard(
                      state: state,
                      onToggle: () =>
                          bloc.add(const GpsCoordinatesRevealToggled()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              BlocBuilder<TrailCubit, TrailState>(
                bloc: _trailCubit,
                builder: (context, trailState) => TrailView(
                  state: trailState,
                  onEnable: () => _trailCubit.enable(),
                  onDisable: () => _trailCubit.disable(),
                  onClear: () => _trailCubit.clear(),
                ),
              ),
              const SizedBox(height: 16),
              BlocBuilder<ChallengeCubit<FixObservation>, ChallengeProgress>(
                bloc: _challengeCubit,
                builder: (context, progress) => ChallengeCard(
                  steps: const [StepKey.walk20m],
                  progress: progress,
                  started: _challengeStarted,
                  onStart: () {
                    setState(() => _challengeStarted = true);
                    if (state.position != null) {
                      final p = state.position!;
                      _challengeCubit.observe(
                        FixObservation(
                          distanceStepMeters: 0,
                          accuracyMeters: p.accuracy,
                        ),
                        DateTime.now(),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text('$label: $value'),
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.state, required this.onToggle});

  final GpsState state;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final position = state.position;
    final ds = DsSemanticColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ds.highContrast ? ds.neutralBg : const Color(0xFFF8FAFC),
        borderRadius: DsRadius.mdAll,
        border: Border.all(color: ds.subtleBorder),
      ),
      child: position == null
          ? const Text(GpsStrings.noPosition)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.isApproximate) const Text(GpsStrings.approximate),
                const SizedBox(height: 8),
                if (state.coordinatesVisible)
                  Text(describePosition(position))
                else
                  const Text(GpsStrings.hiddenCoordinates),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onToggle,
                  icon: Icon(
                    state.coordinatesVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  label: Text(
                    state.coordinatesVisible
                        ? GpsStrings.hideCoordinates
                        : GpsStrings.showCoordinates,
                  ),
                ),
              ],
            ),
    );
  }
}

/// Representación textual de la posición (Req. 5.12).
String describePosition(GeoPosition p) =>
    'Latitud: ${p.latitude.toStringAsFixed(5)}°\n'
    'Longitud: ${p.longitude.toStringAsFixed(5)}°\n'
    'Altitud: ${p.altitude.toStringAsFixed(1)} m\n'
    'Velocidad: ${p.speed.toStringAsFixed(1)} m/s\n'
    'Precisión: ${p.accuracy.toStringAsFixed(1)} m';
