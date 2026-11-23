import 'package:equatable/equatable.dart';

/// Claves de interpretación. El texto en español vive en presentación.
enum InterpretationKey {
  accelFlat,
  accelTilted,
  accelFreeFall,
  accelUnusual,
  luxDark,
  luxIndoor,
  luxBright,
  gpsLowAccuracy,
  gpsGoodAccuracy,
  gyroStill,
  gyroRotating,
  magNormal,
  magInterference,
  baroNormal,
  baroUnusual,
  proxNear,
  proxFar,
  audioQuiet,
  audioConversation,
  audioLoud,
  waiting,
}

enum LightCategory { dark, indoor, bright }

enum AudioCategory { quiet, conversation, loud }

enum Cardinal { n, ne, e, se, s, sw, w, nw }

/// Interpretación de una muestra: clave, valores numéricos y marca de valor
/// inusual.
class Interpretation extends Equatable {
  const Interpretation({
    required this.key,
    this.values = const [],
    this.unusual = false,
  });

  final InterpretationKey key;
  final List<double> values;
  final bool unusual;

  @override
  List<Object?> get props => [key, values, unusual];
}
