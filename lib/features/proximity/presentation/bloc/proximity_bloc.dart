import 'package:hardware/core/sensor_stream/sensor_stream_bloc.dart';
import '../../domain/proximity_sample.dart';
import '../../domain/proximity_service.dart';

export 'package:hardware/core/sensor_stream/sensor_stream_bloc.dart';
export '../../domain/proximity_sample.dart';

/// BLoC de la demo del sensor de proximidad con telemetría enriquecida
/// (Req. 7.6, 7.7, 7.12).
class ProximityBloc extends SensorStreamBloc<ProximitySample> {
  ProximityBloc({
    required ProximityService service,
    super.limiter,
    DateTime Function()? clock,
  }) : super(
         watch: (_) => service.watchDetailed(),
         timeOf: (_) => (clock ?? DateTime.now)(),
       );
}
