import '../../../../domain/services/light_sensor_service.dart';
import '../../sensor_stream/bloc/sensor_stream_bloc.dart';

export '../../sensor_stream/bloc/sensor_stream_bloc.dart';

/// BLoC de la demo del sensor de luz, en lux (Req. 7.6, 7.7, 7.12).
class LightBloc extends SensorStreamBloc<double> {
  LightBloc({
    required LightSensorService service,
    super.limiter,
    DateTime Function()? clock,
  }) : super(
         watch: (_) => service.watch(),
         timeOf: (_) => (clock ?? DateTime.now)(),
       );
}
