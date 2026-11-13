import '../../../../domain/services/proximity_service.dart';
import '../../sensor_stream/bloc/sensor_stream_bloc.dart';

export '../../sensor_stream/bloc/sensor_stream_bloc.dart';

/// BLoC de la demo del sensor de proximidad: cerca/lejos (Req. 7.6, 7.7, 7.12).
class ProximityBloc extends SensorStreamBloc<bool> {
  ProximityBloc({
    required ProximityService service,
    super.limiter,
    DateTime Function()? clock,
  }) : super(
         watch: (_) => service.watch(),
         timeOf: (_) => (clock ?? DateTime.now)(),
       );
}
