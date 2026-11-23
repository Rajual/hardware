import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../bloc/proximity_bloc.dart';

abstract final class ProximityStrings {
  static const String title = 'Sensor de proximidad';
  static const String near = 'Cerca';
  static const String far = 'Lejos';
  static const String recalibrate = 'Recalibrar luz base';
  static const String resetChallenge = 'Reiniciar reto';
  static const String challengeTitle = 'Laboratorio interactivo (3 misiones)';
  static const String mission1Title = '1. Pulso rápido (< 1.5 s)';
  static const String mission1Subtitle =
      'Acerca la mano al borde superior para activar Cerca y retírala rápido.';
  static const String mission2Title = '2. Cobertura sostenida (2.0 s)';
  static const String mission2Subtitle =
      'Mantén la mano cubriendo la parte superior durante 2 segundos seguidos.';
  static const String mission3Title = '3. Gesto de llamada ProToS (≥ 45°)';
  static const String mission3Subtitle =
      'Inclina el móvil verticalmente (≥ 45°) mientras cubres la zona superior.';

  static String semantics(bool near) =>
      near ? 'Objeto cercano' : 'Ningún objeto cercano';
}

/// Vista dinámica e interactiva del sensor de proximidad (Req. 7.6, 7.7, 7.12).
class ProximityView extends StatefulWidget {
  const ProximityView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    this.clock,
    super.key,
  });

  final LifecycleCoordinator? coordinator;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final DateTime Function()? clock;

  @override
  State<ProximityView> createState() => _ProximityViewState();
}

class _ProximityViewState extends State<ProximityView> {
  double? _customBaselineLux;
  bool _wasNear = false;
  int _detectionCount = 0;
  DateTime? _nearStartedAt;
  Duration _currentHold = Duration.zero;
  Duration _lastHold = Duration.zero;
  Timer? _holdTicker;

  bool _mission1Done = false;
  bool _mission2Done = false;
  bool _mission3Done = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void dispose() {
    _holdTicker?.cancel();
    super.dispose();
  }

  ProximitySample? _effectiveSample(ProximitySample? raw) =>
      raw?.withCustomBaseline(_customBaselineLux);

  void _onSampleUpdated(ProximitySample sample) {
    final now = _now();
    if (sample.near && !_wasNear) {
      _wasNear = true;
      _detectionCount += 1;
      _nearStartedAt = now;
      _currentHold = Duration.zero;
      unawaited(HapticFeedback.mediumImpact());
      _startHoldTicker();
    } else if (!sample.near && _wasNear) {
      _wasNear = false;
      final started = _nearStartedAt;
      final held = started != null ? now.difference(started) : _currentHold;
      _lastHold = held;
      _currentHold = Duration.zero;
      _nearStartedAt = null;
      _holdTicker?.cancel();
      _holdTicker = null;
      if (held > Duration.zero &&
          held <= const Duration(milliseconds: 1500) &&
          !_mission1Done) {
        _mission1Done = true;
        unawaited(HapticFeedback.selectionClick());
      }
    } else if (sample.near && _nearStartedAt != null) {
      _currentHold = now.difference(_nearStartedAt!);
    }

    if (sample.near &&
        _currentHold >= const Duration(seconds: 2) &&
        !_mission2Done) {
      _mission2Done = true;
      unawaited(HapticFeedback.heavyImpact());
    }

    if (sample.near && sample.isCallGestureAngle && !_mission3Done) {
      _mission3Done = true;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _startHoldTicker() {
    _holdTicker?.cancel();
    _holdTicker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || !_wasNear || _nearStartedAt == null) return;
      setState(() {
        _currentHold = _now().difference(_nearStartedAt!);
        if (_currentHold >= const Duration(seconds: 2) && !_mission2Done) {
          _mission2Done = true;
          unawaited(HapticFeedback.heavyImpact());
        }
      });
    });
  }

  void _recalibrateBaseline(ProximitySample? raw) {
    final lux = raw?.lux;
    setState(() {
      _customBaselineLux = (lux != null && lux >= 5.0) ? lux : null;
    });
  }

  void _resetChallenge() {
    setState(() {
      _detectionCount = 0;
      _currentHold = Duration.zero;
      _lastHold = Duration.zero;
      _nearStartedAt = _wasNear ? _now() : null;
      _mission1Done = false;
      _mission2Done = false;
      _mission3Done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProximityBloc, SensorStreamState<ProximitySample>>(
      listenWhen: (prev, curr) => prev.lastSample != curr.lastSample,
      listener: (context, state) {
        final effective = _effectiveSample(state.lastSample);
        if (effective != null) {
          setState(() => _onSampleUpdated(effective));
        }
      },
      builder: (context, state) {
        final bloc = context.read<ProximityBloc>();
        final sample = _effectiveSample(state.lastSample);
        final near = sample?.near ?? false;
        final holdToDisplay = near ? _currentHold : _lastHold;
        final secs = (holdToDisplay.inMilliseconds / 1000.0).toStringAsFixed(1);
        final mission2Progress =
            (_currentHold.inMilliseconds / 2000.0).clamp(0.0, 1.0);

        return DsSensorLabTemplate(
          title: ProximityStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: widget.coordinator,
            name: ProximityStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const SensorPaused()),
            resume: () => bloc.add(const SensorResumed()),
            errorOf: (s) => s.error,
          ),
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          sections: [
            if (state.error != null)
              SensorErrorBanner(
                message: state.error!.message,
                onRetry: () => bloc.add(const SensorRetryRequested()),
              ),
            _ProximityRadarCard(sample: sample),
            DsSectionCard(
              footer: sample?.lux != null
                  ? DsActionButton(
                      key: const Key('proximity_recalibrate_button'),
                      label: ProximityStrings.recalibrate,
                      icon: Icons.wb_sunny_outlined,
                      variant: DsButtonVariant.secondary,
                      expand: true,
                      onPressed: () => _recalibrateBaseline(state.lastSample),
                    )
                  : null,
              child: Row(
                children: [
                  Expanded(
                    child: DsMetricTile(
                      icon: Icons.bolt,
                      label: 'Detecciones',
                      value: '$_detectionCount',
                      valueKey: const Key('proximity_detection_count'),
                    ),
                  ),
                  const SizedBox(width: DsSpacing.md),
                  Expanded(
                    child: DsMetricTile(
                      icon: Icons.timer_outlined,
                      label: near ? 'Cobertura activa' : 'Última cobertura',
                      value: '$secs s',
                      valueKey: const Key('proximity_hold_duration'),
                    ),
                  ),
                ],
              ),
            ),
            if (sample != null) _buildTelemetryPanel(context, sample),
            DsMissionChecklistCard(
              title: ProximityStrings.challengeTitle,
              scoreKey: const Key('proximity_challenge_score'),
              missions: [
                DsMissionItem(
                  itemKey: const Key('proximity_mission_1'),
                  done: _mission1Done,
                  title: ProximityStrings.mission1Title,
                  subtitle: ProximityStrings.mission1Subtitle,
                ),
                DsMissionItem(
                  itemKey: const Key('proximity_mission_2'),
                  done: _mission2Done,
                  title: ProximityStrings.mission2Title,
                  subtitle: ProximityStrings.mission2Subtitle,
                  progress: _mission2Done ? 1.0 : mission2Progress,
                ),
                DsMissionItem(
                  itemKey: const Key('proximity_mission_3'),
                  done: _mission3Done,
                  title: ProximityStrings.mission3Title,
                  subtitle: ProximityStrings.mission3Subtitle,
                ),
              ],
              footer: DsActionButton(
                key: const Key('proximity_reset_challenge'),
                label: ProximityStrings.resetChallenge,
                icon: Icons.replay,
                variant: DsButtonVariant.secondary,
                expand: true,
                onPressed: _resetChallenge,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTelemetryPanel(BuildContext context, ProximitySample sample) {
    final ds = DsSemanticColors.of(context);
    final occPct = (sample.occlusionFraction * 100).round();
    final tilt = sample.tiltDegrees;

    return DsTelemetryPanel(
      title: 'Telemetría física multi-sensor',
      children: [
        DsProgressBar(
          label: 'Oclusión óptica (sombra superior)',
          value: sample.occlusionFraction,
          valueText: '$occPct%',
          valueKey: const Key('proximity_occlusion_value'),
        ),
        if (sample.lux != null)
          Text(
            'Luz actual: ${sample.lux!.toStringAsFixed(0)} lx · '
            'Base: ${(sample.baselineLux ?? sample.lux!).toStringAsFixed(0)} lx '
            '(umbral ≥ 62% de sombra)',
            style: DsTypography.bodyMuted(context),
          ),
        if (tilt != null)
          DsProgressBar(
            label: 'Ángulo hacia la oreja (gesto ProToS)',
            value: tilt / 90.0,
            valueText: '${tilt.round()}°',
            valueKey: const Key('proximity_tilt_value'),
            valueColor: sample.isCallGestureAngle ? ds.successFg : null,
          ),
        if (sample.isVirtual)
          const DsBanner(
            tone: DsTone.info,
            message:
                'Sensor virtual ProToS detectado: el driver de llamadas '
                'combina la sombra en el borde superior con el ángulo '
                'de elevación a la oreja (≥ 45°). Puedes activarlo '
                'cubriendo la parte superior con la mano o haciendo '
                'el gesto de contestar una llamada.',
          ),
      ],
    );
  }
}

class _ProximityRadarCard extends StatelessWidget {
  const _ProximityRadarCard({required this.sample});

  final ProximitySample? sample;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    final s = sample;
    final near = s?.near;
    final fraction = s?.proximityFraction ?? 0.0;
    final activeColor = (near ?? false) ? ds.successFg : scheme.primary;

    return DsSectionCard(
      title: s?.sensorName ?? ProximityStrings.title,
      trailing: s != null
          ? DsBadge(
              key: const Key('proximity_percentage_badge'),
              label: '${(fraction * 100).round()}% proximidad',
              tone: (near ?? false) ? DsTone.success : DsTone.info,
            )
          : null,
      child: Column(
        children: [
          SizedBox(
            width: 210,
            height: 210,
            child: CustomPaint(
              painter: _SonarRadarPainter(
                fraction: fraction,
                near: near ?? false,
                primaryColor: activeColor,
                ringColor: scheme.onSurface.withValues(alpha: 0.2),
              ),
              child: Center(
                child: Semantics(
                  label: near == null
                      ? SensorDemoStrings.noData
                      : ProximityStrings.semantics(near),
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        (near ?? false)
                            ? Icons.sensors
                            : Icons.sensors_off_outlined,
                        size: 32,
                        color: activeColor,
                      ),
                      const SizedBox(height: DsSpacing.xs),
                      Text(
                        near == null
                            ? SensorDemoStrings.noData
                            : (near
                                  ? ProximityStrings.near
                                  : ProximityStrings.far),
                        key: const Key('proximity_primary_state'),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontSize: kMinFontSize + 14,
                              fontWeight: FontWeight.w800,
                              color: activeColor,
                            ),
                      ),
                      if (s != null)
                        Text(
                          '~${s.distanceCm.toStringAsFixed(1)} cm',
                          key: const Key('proximity_distance_label'),
                          style: DsTypography.bodyMuted(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (s != null) ...[
            const SizedBox(height: DsSpacing.md),
            Text(
              s.activeSourceLabel,
              key: const Key('proximity_source_label'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: kMinFontSize,
                fontWeight: FontWeight.w600,
                color: activeColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SonarRadarPainter extends CustomPainter {
  const _SonarRadarPainter({
    required this.fraction,
    required this.near,
    required this.primaryColor,
    required this.ringColor,
  });

  final double fraction;
  final bool near;
  final Color primaryColor;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2 - 6;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ringColor;

    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, maxRadius * (i / 4), ringPaint);
    }

    final targetRadius =
        maxRadius * (1.0 - (fraction.clamp(0.0, 1.0) * 0.65));
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = primaryColor.withValues(alpha: near ? 0.22 : 0.10);
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = near ? 4.0 : 2.5
      ..color = primaryColor;

    canvas.drawCircle(center, targetRadius, fillPaint);
    canvas.drawCircle(center, targetRadius, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SonarRadarPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.near != near ||
      oldDelegate.primaryColor != primaryColor;
}
