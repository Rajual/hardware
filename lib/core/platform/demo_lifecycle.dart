import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/platform/lifecycle_coordinator.dart';
import 'package:hardware/core/platform/pausable_subscription.dart';

export 'package:hardware/core/platform/lifecycle_coordinator.dart'
    show LifecycleCoordinator;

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
