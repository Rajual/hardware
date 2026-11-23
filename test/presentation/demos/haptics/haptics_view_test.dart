import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/features/haptics/domain/haptics_service.dart';
import 'package:hardware/features/haptics/presentation/bloc/haptics_cubit.dart';
import 'package:hardware/features/haptics/presentation/view/haptics_view.dart';

import '../../../support/mocks/mock_haptics_service.dart';

Future<HapticsCubit> _pump(
  WidgetTester tester,
  MockHapticsService service,
) async {
  final cubit = HapticsCubit(service: service);
  await cubit.init();
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(value: cubit, child: const HapticsView()),
    ),
  );
  return cubit;
}

void main() {
  test('normalizeHapticPattern limita a 10 segmentos y 50-2000 ms', () {
    final result = normalizeHapticPattern(List.filled(12, 5000));
    expect(result.length, 10);
    expect(result.every((e) => e == 2000), isTrue);
    expect(clampHapticDuration(1), 50);
  });

  blocTest<HapticsCubit, HapticsState>(
    'trigger registra el nombre de la acción',
    build: () => HapticsCubit(service: MockHapticsService()),
    act: (c) => c.trigger(HapticFeedbackKind.mediumImpact),
    verify: (c) => expect(c.state.log, [HapticsStrings.mediumImpact]),
  );

  testWidgets('tres botones de al menos 48x48 que registran el evento', (
    tester,
  ) async {
    final service = MockHapticsService();
    await _pump(tester, service);
    for (final kind in HapticFeedbackKind.values) {
      final finder = find.byKey(Key('haptic_${kind.name}'));
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      await tester.tap(finder);
      await tester.pump();
    }
    expect(service.calls, [
      'feedback:vibrate',
      'feedback:mediumImpact',
      'feedback:selectionClick',
    ]);
    expect(
      find.descendant(
        of: find.byKey(const Key('haptic_log')),
        matching: find.text(HapticsStrings.selectionClick),
      ),
      findsOneWidget,
    );
  });

  testWidgets('sin vibrador muestra "Háptica no disponible" y lo registra', (
    tester,
  ) async {
    await _pump(tester, MockHapticsService(vibratorAvailable: false));
    expect(find.text('Háptica no disponible'), findsNWidgets(2));
  });
}
