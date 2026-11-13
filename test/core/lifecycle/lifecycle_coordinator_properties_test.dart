import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/lifecycle/lifecycle_coordinator.dart';
import 'package:hardware/core/lifecycle/pausable_subscription.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  // Feature: native-hardware-showcase-app, Property 24: Pausa y reanudación restauran las suscripciones activas
  // Validates: Requirements 13.2, 13.3
  Glados(any.list(any.bool), _cfg).test(
    'Property 24: pausar y reanudar deja activas exactamente las que lo '
    'estaban y las inactivas siguen inactivas',
    (initial) async {
      final coordinator = LifecycleCoordinator(attach: false);
      final subs = <PausableSubscription>[
        for (var i = 0; i < initial.length; i++)
          PausableSubscription(
            name: 's$i',
            onPause: () {},
            onResume: () {},
            active: initial[i],
          ),
      ];
      subs.forEach(coordinator.register);

      await coordinator.pauseAll();
      for (final s in subs) {
        ft.expect(s.isActive, isFalse);
      }

      final failures = await coordinator.resumeAll();
      ft.expect(failures, isEmpty);
      for (var i = 0; i < subs.length; i++) {
        ft.expect(subs[i].isActive, initial[i], reason: 'suscripción $i');
      }

      await coordinator.dispose();
    },
  );

  // Feature: native-hardware-showcase-app, Property 24: Pausa y reanudación restauran las suscripciones activas
  // Validates: Requirements 13.2, 13.3
  Glados(any.list(any.bool), _cfg).test(
    'Property 24: el ciclo vía handleStateChange (paused/resumed) también '
    'restaura el estado previo',
    (initial) async {
      final coordinator = LifecycleCoordinator(attach: false);
      final subs = [
        for (var i = 0; i < initial.length; i++)
          PausableSubscription(
            name: 's$i',
            onPause: () {},
            onResume: () {},
            active: initial[i],
          ),
      ];
      subs.forEach(coordinator.register);

      coordinator.handleStateChange(AppLifecycleState.paused);
      await Future<void>.delayed(Duration.zero);
      coordinator.handleStateChange(AppLifecycleState.resumed);
      await Future<void>.delayed(Duration.zero);

      for (var i = 0; i < subs.length; i++) {
        ft.expect(subs[i].isActive, initial[i], reason: 'suscripción $i');
      }

      await coordinator.dispose();
    },
  );
}
