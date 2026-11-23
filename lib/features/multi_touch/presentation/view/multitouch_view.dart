import 'dart:async';
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../bloc/multitouch_cubit.dart';
import '../bloc/refresh_rate_cubit.dart';

/// Textos en español de la demo de multi-touch y refresco de pantalla.
abstract final class MultiTouchStrings {
  static const String title = 'Multi-touch y pantalla';
  static const String tabGestures = 'Gestos';
  static const String tabRefresh = 'Refresco';
  static const String activePointers = 'Punteros activos';
  static const String lastGesture = 'Último gesto';
  static const String noGesture = 'Ninguno';
  static const String touchArea =
      'Área táctil: toca, pellizca, rota o arrastra';
  static const String refreshRate = 'Tasa de refresco';
  static const String measuring = 'Midiendo…';
  static String hz(double v) => '${v.toStringAsFixed(1)} Hz';
  static String gesture(GestureKind? g) => switch (g) {
    null => noGesture,
    GestureKind.tap => 'Toque',
    GestureKind.doubleTap => 'Doble toque',
    GestureKind.pinch => 'Pellizco',
    GestureKind.rotate => 'Rotación',
    GestureKind.drag => 'Arrastre',
  };
}

/// Emite el intervalo entre fotogramas consecutivos a partir de `FrameTiming`.
Stream<Duration> frameIntervalStream() {
  late StreamController<Duration> controller;
  Duration? lastVsync;
  void onTimings(List<FrameTiming> timings) {
    for (final t in timings) {
      final vsync = t.timestampInMicroseconds(FramePhase.vsyncStart);
      final current = Duration(microseconds: vsync);
      final previous = lastVsync;
      lastVsync = current;
      if (previous != null && current > previous) {
        controller.add(current - previous);
      }
    }
  }

  controller = StreamController<Duration>(
    onListen: () => SchedulerBinding.instance.addTimingsCallback(onTimings),
    onCancel: () => SchedulerBinding.instance.removeTimingsCallback(onTimings),
  );
  return controller.stream;
}

/// Vista de la tarjeta multi-touch con la pestaña de refresco de pantalla
/// (Req. 7.9, 7.10, 7.11, Stitch Feature 17: Digitizador Capacitivo).
class MultiTouchView extends StatelessWidget {
  const MultiTouchView({
    this.onOpenTheory,
    this.onBack,
    this.frameIntervals,
    super.key,
  });

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final Stream<Duration>? frameIntervals;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MultiTouchCubit()),
        BlocProvider(
          create: (_) => RefreshRateCubit(
            frameIntervals: frameIntervals ?? frameIntervalStream(),
          ),
        ),
      ],
      child: DefaultTabController(
        length: 2,
        child: DemoScaffold(
          title: MultiTouchStrings.title,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: const Column(
            children: [
              TabBar(
                tabs: [
                  Tab(text: MultiTouchStrings.tabGestures),
                  Tab(text: MultiTouchStrings.tabRefresh),
                ],
              ),
              Expanded(
                child: TabBarView(
                  physics: NeverScrollableScrollPhysics(),
                  children: [_GesturesTab(), _RefreshTab()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GesturesTab extends StatefulWidget {
  const _GesturesTab();

  @override
  State<_GesturesTab> createState() => _GesturesTabState();
}

class _GesturesTabState extends State<_GesturesTab> {
  int _peakPointers = 0;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MultiTouchCubit>();
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlocBuilder<MultiTouchCubit, PointerState>(
            builder: (context, state) {
              if (state.active > _peakPointers) {
                _peakPointers = state.active;
              }
              return Container(
                padding: const EdgeInsets.all(DsSpacing.md),
                decoration: BoxDecoration(
                  color: ds.highContrast ? ds.neutralBg : Colors.white,
                  borderRadius: DsRadius.lgAll,
                  border: Border.all(color: ds.subtleBorder),
                ),
                child: Semantics(
                  liveRegion: true,
                  label:
                      '${MultiTouchStrings.activePointers}: ${state.active}. '
                      '${MultiTouchStrings.lastGesture}: '
                      '${MultiTouchStrings.gesture(state.lastGesture)}',
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: DsSpacing.sm,
                        runSpacing: DsSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${MultiTouchStrings.activePointers}: ${state.active}',
                            style: const TextStyle(
                              fontSize: kMinFontSize,
                              fontWeight: FontWeight.w700,
                              fontFeatures: DsTypography.tabularFigures,
                            ),
                          ),
                          DsBadge(
                            label: 'Pico: $_peakPointers',
                            tone: _peakPointers >= 3
                                ? DsTone.success
                                : DsTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${MultiTouchStrings.lastGesture}: '
                        '${MultiTouchStrings.gesture(state.lastGesture)}',
                        style: const TextStyle(fontSize: kMinFontSize),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Semantics(
              label: MultiTouchStrings.touchArea,
              child: Listener(
                onPointerDown: (_) => cubit.pointerDown(),
                onPointerMove: (_) => cubit.pointerMove(),
                onPointerUp: (_) => cubit.pointerUp(),
                onPointerCancel: (_) => cubit.pointerCancel(),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => cubit.gestureDetected(GestureKind.tap),
                  onDoubleTap: () =>
                      cubit.gestureDetected(GestureKind.doubleTap),
                  onScaleUpdate: (d) {
                    final gesture = _classify(d);
                    if (gesture != null) cubit.gestureDetected(gesture);
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      border: Border.all(color: scheme.primary, width: 2),
                      borderRadius: DsRadius.lgAll,
                    ),
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          MultiTouchStrings.touchArea,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: kMinFontSize),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  GestureKind? _classify(ScaleUpdateDetails d) {
    if (d.pointerCount >= 2) {
      if (d.rotation.abs() > 0.1) return GestureKind.rotate;
      if ((d.scale - 1).abs() > 0.05) return GestureKind.pinch;
      return null;
    }
    return GestureKind.drag;
  }
}

class _RefreshTab extends StatelessWidget {
  const _RefreshTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: DsSpacing.pagePadding,
        child: DsSectionCard(
          eyebrow: 'VSYNC • SCHEDULER BINDING',
          title: MultiTouchStrings.refreshRate,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<RefreshRateCubit, RefreshRateState>(
                builder: (context, state) {
                  final text = state.hz > 0
                      ? MultiTouchStrings.hz(state.hz)
                      : MultiTouchStrings.measuring;
                  return Semantics(
                    liveRegion: true,
                    label: '${MultiTouchStrings.refreshRate}: $text',
                    excludeSemantics: true,
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        fontFeatures: DsTypography.tabularFigures,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
