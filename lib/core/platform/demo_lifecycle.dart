import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

/// Textos del aviso de fallo al reanudar (Req. 13.4).
abstract final class DemoLifecycleStrings {
  static String resumeFailed(String name, String reason) =>
      'No se pudo reanudar $name: $reason';
}

/// Describe cómo una demo se integra con el [LifecycleCoordinator]
/// (Req. 13.1-13.4, 13.8). Se pasa a `DemoScaffold.lifecycle`; con
/// [coordinator] nulo no hace nada.
///
/// - [isActive] informa si la suscripción está entregando datos ahora.
/// - [onPause] se invoca al pasar la app a segundo plano.
/// - [onResume] se invoca solo para las suscripciones que estaban activas
///   antes de la pausa; si lanza, el coordinador la marca inactiva y la demo
///   muestra el motivo.
class DemoLifecycleBinding {
  const DemoLifecycleBinding({
    required this.coordinator,
    required this.name,
    required this.isActive,
    required this.onPause,
    required this.onResume,
  });

  final LifecycleCoordinator? coordinator;
  final String name;
  final bool Function() isActive;
  final FutureOr<void> Function() onPause;
  final FutureOr<void> Function() onResume;

  /// Crea la suscripción pausable que se registra en el coordinador.
  PausableSubscription createSubscription() => _BoundSubscription(this);

  /// Atajo para los Blocs: pausa/reanuda enviando eventos y, al reanudar,
  /// espera brevemente un error del Bloc (véase [resumeAndCheck]).
  static DemoLifecycleBinding forBloc<S>({
    required LifecycleCoordinator? coordinator,
    required String name,
    required BlocBase<S> bloc,
    required bool Function(S state) isActive,
    required void Function() pause,
    required void Function() resume,
    HardwareFailure? Function(S state)? errorOf,
  }) {
    return DemoLifecycleBinding(
      coordinator: coordinator,
      name: name,
      isActive: () => isActive(bloc.state),
      onPause: pause,
      onResume: () => resumeAndCheck<S>(bloc, resume, errorOf ?? (_) => null),
    );
  }
}

class _BoundSubscription extends PausableSubscription {
  _BoundSubscription(this._binding)
    : super(
        name: _binding.name,
        onPause: _binding.onPause,
        onResume: _binding.onResume,
        active: _binding.isActive(),
      );

  final DemoLifecycleBinding _binding;

  // El estado real vive en el Bloc: se consulta en cada llamada.
  @override
  bool get isActive => _binding.isActive();

  @override
  Future<void> pause() {
    if (_binding.isActive()) markActive();
    return super.pause();
  }
}

/// Envía [dispatch] y espera hasta [timeout] a que el Bloc emita un estado con
/// error; en ese caso lanza el mensaje del fallo para que el coordinador
/// marque la suscripción como inactiva (Req. 13.4).
Future<void> resumeAndCheck<S>(
  BlocBase<S> bloc,
  void Function() dispatch,
  HardwareFailure? Function(S state) errorOf, {
  Duration timeout = const Duration(milliseconds: 300),
}) async {
  final completer = Completer<HardwareFailure?>();
  final sub = bloc.stream.listen((s) {
    final failure = errorOf(s);
    if (failure != null && !completer.isCompleted) completer.complete(failure);
  });
  final timer = Timer(timeout, () {
    if (!completer.isCompleted) completer.complete();
  });
  try {
    dispatch();
    final failure = await completer.future;
    if (failure != null) throw StateError(failure.message);
  } finally {
    timer.cancel();
    await sub.cancel();
  }
}

/// Wrapper around a pausable resource (usually a [StreamSubscription]) with a
/// name and an "active" flag, used by `LifecycleCoordinator` (Req. 13.1-13.4).
///
/// `resume` may throw (e.g. permission revoked while paused). In that case the
/// subscription stays inactive and the error is propagated to the caller.
class PausableSubscription {
  PausableSubscription({
    required this.name,
    required FutureOr<void> Function() onPause,
    required FutureOr<void> Function() onResume,
    bool active = true,
  }) : _onPause = onPause,
       _onResume = onResume,
       _active = active;

  /// Wraps a [StreamSubscription] using its native pause/resume.
  factory PausableSubscription.fromStream(
    String name,
    StreamSubscription<dynamic> subscription,
  ) {
    return PausableSubscription(
      name: name,
      onPause: subscription.pause,
      onResume: subscription.resume,
      active: !subscription.isPaused,
    );
  }

  final String name;
  final FutureOr<void> Function() _onPause;
  final FutureOr<void> Function() _onResume;
  bool _active;

  /// Whether the subscription is currently delivering data.
  bool get isActive => _active;

  /// Pauses the subscription. No-op when already inactive.
  Future<void> pause() async {
    if (!_active) return;
    // Mark inactive even if the underlying pause throws: it must not be
    // considered active afterwards.
    _active = false;
    await _onPause();
  }

  /// Resumes the subscription. No-op when already active. On failure the
  /// subscription remains inactive and the error is rethrown.
  Future<void> resume() async {
    if (_active) return;
    await _onResume();
    _active = true;
  }

  /// Marks the subscription as inactive without invoking callbacks (e.g. the
  /// user stopped the demo manually, or the demo was disposed).
  void markInactive() => _active = false;

  /// Marks the subscription as active without invoking callbacks (e.g. the
  /// user started it manually).
  void markActive() => _active = true;
}

/// Failure to resume one subscription after `AppLifecycleState.resumed`.
class ResumeFailure {
  const ResumeFailure({
    required this.subscriptionName,
    required this.error,
    this.stackTrace,
  });

  final String subscriptionName;
  final Object error;
  final StackTrace? stackTrace;

  /// Human-readable reason shown by the demo (Req. 13.4).
  String get reason => error.toString();
}

/// Pauses registered subscriptions on `paused` and resumes only those that
/// were active before the pause, reporting failures per subscription
/// (Req. 13.1-13.4, 13.8; Property 24).
class LifecycleCoordinator {
  /// Creates the coordinator. When [attach] is true (default) it listens to
  /// the app lifecycle through [AppLifecycleListener]; tests may pass false
  /// and call [handleStateChange] directly.
  LifecycleCoordinator({this.onResumeFailure, bool attach = true}) {
    if (attach) {
      _listener = AppLifecycleListener(onStateChange: handleStateChange);
    }
  }

  /// Called once per subscription that fails to resume.
  void Function(ResumeFailure failure)? onResumeFailure;

  final List<PausableSubscription> _registry = [];
  final Set<PausableSubscription> _pausedByLifecycle = {};
  final StreamController<ResumeFailure> _failures =
      StreamController<ResumeFailure>.broadcast();
  AppLifecycleListener? _listener;

  /// Stream of resume failures (alternative to [onResumeFailure]).
  Stream<ResumeFailure> get failures => _failures.stream;

  /// Registered subscriptions (read-only view).
  List<PausableSubscription> get subscriptions => List.unmodifiable(_registry);

  void register(PausableSubscription subscription) {
    if (!_registry.contains(subscription)) _registry.add(subscription);
  }

  void unregister(PausableSubscription subscription) {
    _registry.remove(subscription);
    _pausedByLifecycle.remove(subscription);
  }

  /// Dispatches lifecycle transitions.
  void handleStateChange(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        unawaited(pauseAll());
      case AppLifecycleState.resumed:
        unawaited(resumeAll());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Pauses every active subscription and remembers which ones were active.
  Future<void> pauseAll() async {
    // Do not overwrite the remembered set if already paused (repeated event).
    final active = _registry.where((s) => s.isActive).toList();
    _pausedByLifecycle.addAll(active);
    await Future.wait(
      active.map((s) async {
        try {
          await s.pause();
        } on Object catch (_) {
          // Pause errors are non-fatal; subscription is already inactive.
        }
      }),
    );
  }

  /// Resumes only the subscriptions paused by [pauseAll]. Returns the failures;
  /// each is also emitted via [failures] and [onResumeFailure].
  Future<List<ResumeFailure>> resumeAll() async {
    final toResume = _pausedByLifecycle.where(_registry.contains).toList();
    _pausedByLifecycle.clear();

    final failures = <ResumeFailure>[];
    await Future.wait(
      toResume.map((s) async {
        try {
          await s.resume();
        } on Object catch (e, st) {
          s.markInactive();
          failures.add(
            ResumeFailure(subscriptionName: s.name, error: e, stackTrace: st),
          );
        }
      }),
    );

    for (final failure in failures) {
      if (!_failures.isClosed) _failures.add(failure);
      onResumeFailure?.call(failure);
    }
    return failures;
  }

  Future<void> dispose() async {
    _listener?.dispose();
    _listener = null;
    _registry.clear();
    _pausedByLifecycle.clear();
    await _failures.close();
  }
}
