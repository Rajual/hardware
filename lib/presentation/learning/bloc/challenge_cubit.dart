import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/rules/learning/challenge_engine.dart';

/// Cubit del reto guiado de una demo.
///
/// No abre suscripciones: la vista le entrega las observaciones con la marca
/// de tiempo de la muestra. Toda la lógica vive en [ChallengeEngine].
class ChallengeCubit<O> extends Cubit<ChallengeProgress> {
  ChallengeCubit(ChallengeEngine<O> engine)
    : _engine = engine,
      super(engine.start());

  final ChallengeEngine<O> _engine;

  /// Procesa una observación y emite el progreso solo si cambió.
  void observe(O observation, DateTime at) {
    emit(_engine.advance(state, observation, at));
  }

  /// Omite el paso en curso.
  void skip() => emit(_engine.skip(state));

  /// Reintenta el paso agotado.
  void retryStep() => emit(_engine.retryStep(state));

  /// Reinicia el reto desde el primer paso.
  void reset() => emit(_engine.reset());
}
