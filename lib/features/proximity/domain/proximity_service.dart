import 'package:hardware/core/foundation/hardware_failure.dart';

import 'proximity_sample.dart';

abstract interface class ProximityService {
  /// `true` si hay un objeto cercano.
  Stream<Result<bool>> watch();

  /// Telemetría enriquecida de proximidad, oclusión óptica e inclinación.
  Stream<Result<ProximitySample>> watchDetailed() =>
      watch().map((r) => r.map(ProximitySample.fromBool));
}
