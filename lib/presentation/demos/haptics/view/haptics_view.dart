import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/services/haptics_service.dart';
import '../../../widgets/demo_scaffold.dart';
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

/// Vista de la demo de háptica (Req. 9.7-9.11).
/// Requiere un [HapticsCubit] provisto por un ancestro.
class HapticsView extends StatelessWidget {
  const HapticsView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  static const List<HapticFeedbackKind> _kinds = HapticFeedbackKind.values;

  static const Size _minTarget = Size(48, 48);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HapticsCubit, HapticsState>(
      builder: (context, state) {
        final cubit = context.read<HapticsCubit>();
        final textTheme = Theme.of(context).textTheme;
        return DemoScaffold(
          title: HapticsViewStrings.title,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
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
              Text(HapticsViewStrings.buttons, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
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
              if (state.vibrationSupported ?? false) ...[
                const SizedBox(height: 24),
                Text(HapticsViewStrings.custom, style: textTheme.titleMedium),
                Text('${HapticsViewStrings.duration}: ${state.durationMs}'),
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
                  style: ElevatedButton.styleFrom(minimumSize: _minTarget),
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
                      style: OutlinedButton.styleFrom(minimumSize: _minTarget),
                      onPressed:
                          state.pattern.length >= kHapticMaxPatternSegments
                          ? null
                          : () => cubit.addSegment(state.durationMs),
                      child: const Text(HapticsViewStrings.addSegment),
                    ),
                    OutlinedButton(
                      key: const Key('haptic_remove_segment'),
                      style: OutlinedButton.styleFrom(minimumSize: _minTarget),
                      onPressed: state.pattern.isEmpty
                          ? null
                          : cubit.removeLastSegment,
                      child: const Text(HapticsViewStrings.removeSegment),
                    ),
                    ElevatedButton(
                      key: const Key('haptic_play_pattern'),
                      style: ElevatedButton.styleFrom(minimumSize: _minTarget),
                      onPressed: state.pattern.isEmpty
                          ? null
                          : cubit.vibratePattern,
                      child: const Text(HapticsViewStrings.playPattern),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Text(HapticsViewStrings.log, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Semantics(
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
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                entry,
                                style: const TextStyle(fontSize: kMinFontSize),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
