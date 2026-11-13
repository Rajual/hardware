import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/accuracy_level.dart';
import '../../../../domain/entities/geo_position.dart';
import '../../../../domain/entities/permission_state.dart';
import '../../../../domain/services/gps_service.dart';
import '../../../../domain/services/permission_gateway.dart';
import '../../../permissions/permission_flow_gate.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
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
  static const String accuracyLow = 'Baja';
  static const String accuracyMedium = 'Media';
  static const String accuracyHigh = 'Alta';
  static const String getPosition = 'Obtener posición';
  static const String loading = 'Obteniendo posición…';
  static const String tracking = 'Rastreo en tiempo real';
  static const String distanceFilter = 'Filtro de distancia';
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

/// Vista de la demo de GPS (Req. 5.1, 5.4, 5.7, 5.8, 5.10–5.12, 14.3, 14.4).
///
/// El contenido solo se construye cuando [PermissionFlowGate] permite usar la
/// funcionalidad, por lo que con permiso denegado nunca se solicita posición.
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

  /// Coordinador de ciclo de vida (Req. 13.1-13.4); `null` lo desactiva.
  final LifecycleCoordinator? coordinator;

  /// Pausa el rastreo en segundo plano y lo reanuda solo si estaba activo.
  DemoLifecycleBinding _lifecycle(GpsBloc bloc) => DemoLifecycleBinding.forBloc(
    coordinator: coordinator,
    name: GpsStrings.title,
    bloc: bloc,
    isActive: (s) => s.tracking,
    pause: () => bloc.add(const GpsTrackingToggled(enabled: false)),
    resume: () => bloc.add(const GpsTrackingToggled(enabled: true)),
    errorOf: (s) => s.failure,
  );

  /// Crea el [GpsBloc]; `BlocProvider` lo cierra al salir (cancela el rastreo).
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

  @override
  void initState() {
    super.initState();
    context.read<GpsBloc>().add(const GpsStarted());
  }

  Future<void> _askConsent() async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    final bloc = context.read<GpsBloc>();
    final consented = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(GpsStrings.consentTitle),
        content: const Text(GpsStrings.consentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(GpsStrings.consentReject),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(GpsStrings.consentAccept),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (bloc.isClosed) return;
    bloc.add(GpsIpConsentAnswered(consented: consented ?? false));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GpsBloc, GpsState>(
      listenWhen: (a, b) => !a.ipConsentRequired && b.ipConsentRequired,
      listener: (context, state) => _askConsent(),
      builder: (context, state) {
        final bloc = context.read<GpsBloc>();
        final disabled = state.serviceStatus == LocationServiceStatus.disabled;
        return ListView(
          padding: const EdgeInsets.all(16),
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
              _Warning(
                text: GpsStrings.disabledWarning,
                actionLabel: GpsStrings.openLocationSettings,
                onAction: widget.onOpenLocationSettings,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              GpsStrings.accuracyLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<AccuracyLevel>(
              segments: [
                for (final level in AccuracyLevel.values)
                  ButtonSegment(
                    value: level,
                    label: Text(GpsStrings.accuracyName(level)),
                  ),
              ],
              selected: {state.accuracy},
              onSelectionChanged: (s) => bloc.add(GpsAccuracyChanged(s.first)),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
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
              child: Row(
                children: [
                  Text('${state.distanceFilterMeters} m'),
                  Expanded(
                    child: Slider(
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: disabled || state.loading
                  ? null
                  : () => bloc.add(const GpsPositionRequested()),
              child: Text(
                state.loading ? GpsStrings.loading : GpsStrings.getPosition,
              ),
            ),
            if (state.failure != null) ...[
              const SizedBox(height: 12),
              _Warning(
                text: state.failure!.message,
                actionLabel: GpsStrings.retry,
                onAction: () => bloc.add(const GpsPositionRequested()),
              ),
            ],
            const SizedBox(height: 16),
            _PositionCard(
              state: state,
              onToggle: () => bloc.add(const GpsCoordinatesRevealToggled()),
            ),
          ],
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

class _Warning extends StatelessWidget {
  const _Warning({
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
