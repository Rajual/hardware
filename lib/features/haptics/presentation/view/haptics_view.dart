import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../../domain/haptics_service.dart';
import '../bloc/haptics_cubit.dart';

abstract final class HapticsViewStrings {
  static const String title = 'Háptica';
  static const String buttons = 'Respuestas hápticas del sistema';
  static const String custom = 'Vibración personalizada';
  static const String duration = 'Duración (ms)';
  static const String vibrateNow = 'Vibrar';
  static const String pattern = 'Patrón (máx. 10 segmentos)';
  static const String addSegment = 'Añadir segmento';
  static const String removeSegment = 'Quitar segmento';
  static const String playPattern = 'Reproducir patrón';
  static const String log = 'Registro de eventos';
  static const String emptyLog = 'Sin eventos todavía';
}

/// Vista de la demo de háptica (Req. 9.7-9.11, Stitch Feature 15:
/// Secuenciador LRA/ERM + Mini-Juego Adivina el Impulso Háptico).
class HapticsView extends StatefulWidget {
  const HapticsView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<HapticsView> createState() => _HapticsViewState();
}

class _HapticsViewState extends State<HapticsView> {
  static const List<HapticFeedbackKind> _kinds = HapticFeedbackKind.values;
  static const Size _minTarget = Size(48, 48);

  int _secretIndex = 0;
  HapticFeedbackKind? _secretKind;
  String? _guessFeedback;
  int _score = 0;

  void _emitSecretPulse(HapticsCubit cubit) {
    final target = _kinds[_secretIndex % _kinds.length];
    _secretIndex += 1;
    setState(() {
      _secretKind = target;
      _guessFeedback = 'Pulso emitido. ¿Cuál sentiste?';
    });
    cubit.trigger(target);
  }

  void _guessPulse(HapticFeedbackKind kind) {
    if (_secretKind == null) return;
    setState(() {
      if (kind == _secretKind) {
        _score += 1;
        _guessFeedback = '¡Correcto! Era ${HapticsStrings.name(kind)}.';
        _secretKind = null;
      } else {
        _guessFeedback = 'No era ${HapticsStrings.name(kind)}. ¡Intenta otro!';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HapticsCubit, HapticsState>(
      builder: (context, state) {
        final cubit = context.read<HapticsCubit>();
        final textTheme = Theme.of(context).textTheme;
        return DemoScaffold(
          title: HapticsViewStrings.title,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.unavailable)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      HapticsStrings.unavailable,
                      style: textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: kMinFontSize + 2,
                      ),
                    ),
                  ),
                DsSectionCard(
                  eyebrow: 'ACTUADOR LRA / ERM',
                  title: HapticsViewStrings.buttons,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final kind in _kinds)
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: _minTarget.width,
                            minHeight: _minTarget.height,
                          ),
                          child: ElevatedButton(
                            key: Key('haptic_${kind.name}'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: _minTarget,
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            onPressed: () => cubit.trigger(kind),
                            child: Text(HapticsStrings.name(kind)),
                          ),
                        ),
                    ],
                  ),
                ),
                if (state.vibrationSupported ?? false) ...[
                  const SizedBox(height: 16),
                  DsSectionCard(
                    eyebrow: 'SECUENCIADOR DE PULSOS',
                    title: HapticsViewStrings.custom,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${HapticsViewStrings.duration}: ${state.durationMs}',
                        ),
                        Slider(
                          key: const Key('haptic_duration'),
                          value: state.durationMs.toDouble(),
                          min: kHapticMinDurationMs.toDouble(),
                          max: kHapticMaxDurationMs.toDouble(),
                          label: '${state.durationMs} ms',
                          semanticFormatterCallback: (v) => '${v.round()} ms',
                          onChanged: (v) => cubit.setDuration(v.round()),
                        ),
                        ElevatedButton(
                          key: const Key('haptic_vibrate_custom'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: _minTarget,
                          ),
                          onPressed: cubit.vibrateCustom,
                          child: const Text(HapticsViewStrings.vibrateNow),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${HapticsViewStrings.pattern}: ${state.pattern.join(', ')}',
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              key: const Key('haptic_add_segment'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: _minTarget,
                              ),
                              onPressed:
                                  state.pattern.length >=
                                      kHapticMaxPatternSegments
                                  ? null
                                  : () => cubit.addSegment(state.durationMs),
                              child: const Text(HapticsViewStrings.addSegment),
                            ),
                            OutlinedButton(
                              key: const Key('haptic_remove_segment'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: _minTarget,
                              ),
                              onPressed: state.pattern.isEmpty
                                  ? null
                                  : cubit.removeLastSegment,
                              child: const Text(
                                HapticsViewStrings.removeSegment,
                              ),
                            ),
                            ElevatedButton(
                              key: const Key('haptic_play_pattern'),
                              style: ElevatedButton.styleFrom(
                                minimumSize: _minTarget,
                              ),
                              onPressed: state.pattern.isEmpty
                                  ? null
                                  : cubit.vibratePattern,
                              child: const Text(HapticsViewStrings.playPattern),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                DsSectionCard(
                  eyebrow: 'TELEMETRÍA DE ACTUADOR',
                  title: HapticsViewStrings.log,
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    child: state.log.isEmpty
                        ? const Text(HapticsViewStrings.emptyLog)
                        : Column(
                            key: const Key('haptic_log'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final entry in state.log)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    entry,
                                    style: const TextStyle(
                                      fontSize: kMinFontSize,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                DsSectionCard(
                  eyebrow: 'DINÁMICA TÁCTIL',
                  title: 'Juego: Adivina el Impulso Háptico',
                  trailing: DsBadge(
                    label: 'Aciertos: $_score',
                    tone: _score > 0 ? DsTone.success : DsTone.info,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DsActionButton(
                        label: 'Emitir pulso secreto',
                        icon: Icons.vibration,
                        onPressed: () => _emitSecretPulse(cubit),
                      ),
                      if (_guessFeedback != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _guessFeedback!,
                          style: const TextStyle(
                            fontSize: kMinFontSize,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (_secretKind != null) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final k in _kinds)
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: _minTarget,
                                ),
                                onPressed: () => _guessPulse(k),
                                child: Text('¿${HapticsStrings.name(k)}?'),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
